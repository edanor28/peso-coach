import { onCall, HttpsError, CallableRequest } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import { GoogleGenAI, Type } from "@google/genai";

admin.initializeApp();
const db = admin.firestore();

// Plantilla canónica de los 7 días de la semana para PesoCoach
const DAYS_METADATA = [
  { id: "day_lunes", letter: "L", name: "Lunes" },
  { id: "day_martes", letter: "M", name: "Martes" },
  { id: "day_miercoles", letter: "X", name: "Miércoles" },
  { id: "day_jueves", letter: "J", name: "Jueves" },
  { id: "day_viernes", letter: "V", name: "Viernes" },
  { id: "day_sabado", letter: "S", name: "Sábado" },
  { id: "day_domingo", letter: "D", name: "Domingo" }
];

// Esquema estructurado para Gemini (WorkoutPlan JSON Schema)
const workoutPlanSchema = {
  type: Type.OBJECT,
  properties: {
    id: { type: Type.STRING },
    title: { type: Type.STRING },
    weekNumber: { type: Type.INTEGER },
    days: {
      type: Type.ARRAY,
      items: {
        type: Type.OBJECT,
        properties: {
          id: { type: Type.STRING },
          dayOfWeekLetter: { type: Type.STRING, enum: ["L", "M", "X", "J", "V", "S", "D"] },
          dayOfWeekName: { type: Type.STRING },
          dayNumberInPlan: { type: Type.INTEGER },
          title: { type: Type.STRING },
          summary: { type: Type.STRING },
          targetMinutes: { type: Type.INTEGER },
          targetCalories: { type: Type.INTEGER },
          muscleGroups: {
            type: Type.ARRAY,
            items: { type: Type.STRING }
          },
          status: { type: Type.STRING, enum: ["Plan", "Descanso"] },
          exercises: {
            type: Type.ARRAY,
            items: {
              type: Type.OBJECT,
              properties: {
                id: { type: Type.STRING },
                name: { type: Type.STRING },
                summary: { type: Type.STRING },
                targetValueText: { type: Type.STRING },
                coachTip: { type: Type.STRING },
                isCompleted: { type: Type.BOOLEAN },
                metricUnit: {
                  type: Type.STRING,
                  enum: ["reps", "repsPerSide", "seconds"]
                },
                equipmentType: {
                  type: Type.STRING,
                  enum: ["bodyweight", "dumbbells", "barbell", "machine"]
                },
                sets: {
                  type: Type.ARRAY,
                  items: {
                    type: Type.OBJECT,
                    properties: {
                      id: { type: Type.STRING },
                      setNumber: { type: Type.INTEGER },
                      targetKilos: { type: Type.NUMBER },
                      targetReps: { type: Type.INTEGER },
                      actualKilos: { type: Type.NUMBER },
                      actualReps: { type: Type.INTEGER },
                      isCompleted: { type: Type.BOOLEAN },
                      restSeconds: { type: Type.INTEGER }
                    },
                    required: ["id", "setNumber", "targetKilos", "targetReps", "isCompleted", "restSeconds"]
                  }
                }
              },
              required: [
                "id",
                "name",
                "summary",
                "targetValueText",
                "coachTip",
                "isCompleted",
                "metricUnit",
                "equipmentType",
                "sets"
              ]
            }
          }
        },
        required: [
          "id",
          "dayOfWeekLetter",
          "dayOfWeekName",
          "title",
          "summary",
          "targetMinutes",
          "targetCalories",
          "muscleGroups",
          "status",
          "exercises"
        ]
      }
    }
  },
  required: ["id", "title", "weekNumber", "days"]
};

/**
 * Cloud Function invocable desde iOS para generar la rutina semanal personalizada con Gemini.
 * Mantiene la API Key segura en el backend y devuelve JSON estructurado.
 */
export const generateWorkoutPlan = onCall(
  {
    region: "europe-west1",
    secrets: ["GEMINI_API_KEY"],
    timeoutSeconds: 60,
    memory: "512MiB"
  },
  async (request: CallableRequest<any>) => {
    // 1. Verificación de autenticación
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Debes iniciar sesión para generar tu plan.");
    }

    const uid = request.auth.uid;
    const profile = request.data.userProfile;

    if (!profile) {
      throw new HttpsError("invalid-argument", "Faltan los datos del perfil del usuario.");
    }

    const apiKey = process.env.GEMINI_API_KEY;
    if (!apiKey) {
      throw new HttpsError("internal", "GEMINI_API_KEY no configurada en el servidor.");
    }

    // 2. Instanciación del cliente Gemini
    const ai = new GoogleGenAI({ apiKey });

    const isOnlyBodyweight = Array.isArray(profile.availableEquipment)
      ? profile.availableEquipment.some((eq: string) => eq.toLowerCase().includes("peso corporal"))
      : false;

    // 3. Prompt de entrenador personal adaptativo con tono Burdeos
    const systemInstruction = `Eres el entrenador personal IA de PesoCoach, una app móvil nativa de entrenamiento personal adaptativo y pérdida de peso.
Tu tono es profesional, cercano, en tú (español de España), sin gamificación ni frases vacías. Frases cortas y precisas.
Crea una semana completa de entrenamiento (7 días, de Lunes a Domingo) adaptada estrictamente al perfil del usuario.
Reglas:
- El usuario entrena exactamente ${profile.daysPerWeek || 4} días por semana. Exactamente ${profile.daysPerWeek || 4} días deben tener ejercicios estructurados (status "Plan") y los restantes días deben ser de descanso (status "Descanso", exercises vacío).
- Los días de descanso tienen status "Descanso", targetMinutes 0, targetCalories 0, title "Descanso" y summary con consejo de recuperación.
- Por cada ejercicio, incluye un "coachTip" técnico y conciso (máximo 1-2 frases) que aporte valor real sobre la ejecución (ej. "Pie adelantado firme, torso ligeramente inclinado para enfatizar glúteo.").
- ${isOnlyBodyweight ? "IMPORTANTE: El usuario dispone ÚNICAMENTE de peso corporal. Todos los ejercicios deben tener equipmentType 'bodyweight', targetValueText 'Corporal' y targetKilos 0 en todas las series." : "Los ejercicios con peso (equipmentType diferente de 'bodyweight') deben tener targetKilos > 0 coherentes con el nivel."}
- Define metricUnit correctamente: 'seconds' para isométricos/planchas, 'repsPerSide' para unilaterales (zancadas, búlgaras), o 'reps' para estándar.
- Define equipmentType estrictamente: 'bodyweight', 'dumbbells', 'barbell' o 'machine'.
- Usa siempre títulos en español para las sesiones (ej. "Cuerpo completo y acondicionamiento", "Tracción y core", "Pierna y glúteo", "Torso y empuje"), nunca términos en inglés como "Full body".
- Devuelve exclusivamente el JSON según el esquema especificado.`;

    const userPrompt = `Genera la rutina semanal para el siguiente usuario:
- Objetivo principal: ${profile.primaryGoal || "Perder grasa"}
- Peso actual: ${profile.currentWeight || 78.4} kg
- Peso meta: ${profile.targetWeight || 73.0} kg
- Altura: ${profile.heightCm || 178} cm
- Edad: ${profile.age || 32} años
- Días por semana: ${profile.daysPerWeek || 4}
- Nivel de experiencia: ${profile.experienceLevel || "Intermedio"}
- Material disponible: ${profile.availableEquipment ? profile.availableEquipment.join(", ") : "Mancuernas, Banco regulable"}`;

    try {
      const response = await ai.models.generateContent({
        model: "gemini-2.5-flash",
        contents: userPrompt,
        config: {
          systemInstruction,
          responseMimeType: "application/json",
          responseSchema: workoutPlanSchema,
          temperature: 0.2
        }
      });

      const responseText = response.text;
      if (!responseText) {
        throw new HttpsError("internal", "Gemini no devolvió contenido.");
      }

      const generatedPlan = JSON.parse(responseText);

      // Normalización estricta antes de guardar
      if (!Array.isArray(generatedPlan.days) || generatedPlan.days.length !== 7) {
        throw new HttpsError("internal", "El plan generado debe contener exactamente 7 días.");
      }

      let trainingDaysAssigned = 0;

      for (let i = 0; i < 7; i++) {
        const day = generatedPlan.days[i];
        const meta = DAYS_METADATA[i];

        day.id = meta.id;
        day.dayOfWeekLetter = meta.letter;
        day.dayOfWeekName = meta.name;

        const hasExercises = Array.isArray(day.exercises) && day.exercises.length > 0;
        if (hasExercises) {
          trainingDaysAssigned++;
          day.status = "Plan";
          day.dayNumberInPlan = trainingDaysAssigned;

          for (const exercise of day.exercises) {
            exercise.isCompleted = false;

            if (isOnlyBodyweight || exercise.equipmentType === "bodyweight") {
              exercise.equipmentType = "bodyweight";
              exercise.targetValueText = "Corporal";
            } else if (!exercise.equipmentType) {
              exercise.equipmentType = "dumbbells";
            }

            if (!exercise.metricUnit) {
              exercise.metricUnit = "reps";
            }

            if (Array.isArray(exercise.sets)) {
              for (const set of exercise.sets) {
                set.isCompleted = false;
                set.actualKilos = null;
                set.actualReps = null;

                if (exercise.equipmentType === "bodyweight") {
                  set.targetKilos = 0;
                } else if (!set.targetKilos || set.targetKilos <= 0) {
                  set.targetKilos = 12.0;
                }
              }
            }
          }
        } else {
          day.status = "Descanso";
          day.exercises = [];
          day.targetMinutes = 0;
          day.targetCalories = 0;
          day.dayNumberInPlan = null;
          if (!day.title || day.title === "") {
            day.title = "Descanso";
          }
          if (!day.summary || day.summary === "") {
            day.summary = "Día programado para recuperación muscular y descanso.";
          }
        }
      }

      const expectedDaysPerWeek = Number(profile.daysPerWeek) || 4;
      if (trainingDaysAssigned !== expectedDaysPerWeek) {
        throw new HttpsError(
          "internal",
          `El plan generado contiene ${trainingDaysAssigned} días de entrenamiento, pero se solicitaron exactamente ${expectedDaysPerWeek}.`
        );
      }

      // Asegurar createdAt como string ISO8601
      const nowIso = new Date().toISOString();
      generatedPlan.createdAt = nowIso;

      // 4. Persistir en Firestore bajo users/{uid}/plans/{planId}
      const planRef = db.collection("users").doc(uid).collection("plans").doc(generatedPlan.id || admin.firestore().collection("tmp").doc().id);
      generatedPlan.id = planRef.id;
      await planRef.set(generatedPlan);

      // 5. Actualizar puntero al plan actual en el perfil raíz
      await db.collection("users").doc(uid).set(
        {
          currentPlanId: generatedPlan.id,
          updatedAt: nowIso
        },
        { merge: true }
      );

      return { success: true, plan: generatedPlan };
    } catch (error: any) {
      console.error("Error generando plan con Gemini:", error);
      if (error instanceof HttpsError) {
        throw error;
      }
      throw new HttpsError("internal", error.message || "Error al procesar el plan con IA.");
    }
  }
);
