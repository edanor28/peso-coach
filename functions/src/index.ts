import { onCall, HttpsError, CallableRequest } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import { GoogleGenAI, Type } from "@google/genai";

admin.initializeApp();
const db = admin.firestore();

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
          status: { type: Type.STRING, enum: ["Hecho", "Hoy", "Plan", "Descanso"] },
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
              required: ["id", "name", "summary", "targetValueText", "coachTip", "isCompleted", "sets"]
            }
          }
        },
        required: ["id", "dayOfWeekLetter", "dayOfWeekName", "title", "summary", "targetMinutes", "targetCalories", "muscleGroups", "status", "exercises"]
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

    // 3. Prompt de entrenador personal adaptativo con tono Burdeos
    const systemInstruction = `Eres el entrenador personal IA de PesoCoach, una app móvil nativa de entrenamiento personal adaptativo y pérdida de peso.
Tu tono es profesional, cercano, en tú (español de España), sin gamificación ni frases vacías. Frases cortas y precisas.
Crea una semana completa de entrenamiento (7 días, de Lunes a Domingo) adaptada estrictamente al perfil del usuario.
Reglas:
- Si el usuario entrena N días por semana (ej. 4), exactamente N días deben tener ejercicios estructurados y 7-N días deben ser días de descanso (status "Descanso", exercises vacío).
- El primer día de entrenamiento de la semana debe tener status "Hoy" y los siguientes días de entrenamiento status "Plan".
- Los días de descanso tienen status "Descanso", targetMinutes 0, targetCalories 0, title "Descanso" y summary con consejo de recuperación.
- Por cada ejercicio, incluye un "coachTip" técnico y conciso (máximo 1-2 frases) que aporte valor real sobre la ejecución (ej. "Pie adelantado firme, torso ligeramente inclinado para enfatizar glúteo.").
- Ajusta el volumen, kilos y repeticiones a su experiencia (${profile.experienceLevel}), objetivo (${profile.primaryGoal}) y material disponible (${profile.availableEquipment ? profile.availableEquipment.join(", ") : "peso corporal"}).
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
      generatedPlan.createdAt = admin.firestore.Timestamp.now();

      // 4. Persistir en Firestore bajo users/{uid}/plans/{planId}
      const planRef = db.collection("users").doc(uid).collection("plans").doc(generatedPlan.id || admin.firestore().collection("tmp").doc().id);
      generatedPlan.id = planRef.id;
      await planRef.set(generatedPlan);

      // 5. Actualizar puntero al plan actual en el perfil raíz
      await db.collection("users").doc(uid).set(
        {
          currentPlanId: generatedPlan.id,
          updatedAt: admin.firestore.FieldValue.serverTimestamp()
        },
        { merge: true }
      );

      return { success: true, plan: generatedPlan };
    } catch (error: any) {
      console.error("Error generando plan con Gemini:", error);
      throw new HttpsError("internal", error.message || "Error al procesar el plan con IA.");
    }
  }
);

