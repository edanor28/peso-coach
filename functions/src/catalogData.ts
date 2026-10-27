export type ExerciseCategory =
  | 'upperPush'
  | 'upperPull'
  | 'lowerKneeDominant'
  | 'lowerPosteriorChain'
  | 'coreStability'
  | 'cardioMetabolic';

export type HomeEquipment =
  | 'bodyweight'
  | 'chair_box'
  | 'dumbbells'
  | 'resistance_band'
  | 'pull_up_bar';

export type CameraAngle =
  | 'threeQuarter45'
  | 'sideProfile90'
  | 'frontOrtho'
  | 'overhead45';

export interface CatalogExercise {
  id: string;
  displayName: string;
  category: ExerciseCategory;
  homeEquipment: HomeEquipment;
  isSilentApartmentFriendly: boolean;
  primaryMuscle: string;
  cameraAngle: CameraAngle;
  technicalCues: [string, string, string];
  videoStoragePath: string;
  posterStoragePath: string;
}

export const CANONICAL_CATALOG: CatalogExercise[] = [
  {
    "id": "push_up_standard",
    "displayName": "Flexiones clásicas",
    "category": "upperPush",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Pectorales",
    "cameraAngle": "overhead45",
    "technicalCues": [
      "Controlled eccentric lowering until chest is just above the mat with elbows at 45 degrees",
      "Isometric bottom pause",
      "Smooth concentric push"
    ],
    "videoStoragePath": "exercises/videos/push_up_standard_loop.mp4",
    "posterStoragePath": "exercises/posters/push_up_standard_poster.webp"
  },
  {
    "id": "knee_push_up",
    "displayName": "Flexiones con rodillas apoyadas",
    "category": "upperPush",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Pectorales",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Controlled lowering of the torso pivoting from the knees",
      "Pause near the mat",
      "Press back to the exact starting frame posture."
    ],
    "videoStoragePath": "exercises/videos/knee_push_up_loop.mp4",
    "posterStoragePath": "exercises/posters/knee_push_up_poster.webp"
  },
  {
    "id": "incline_push_up_surface",
    "displayName": "Flexiones inclinadas en apoyo alto",
    "category": "upperPush",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Pectorales",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Lowering chest toward the elevated bench edge",
      "Isometric pause",
      "Controlled push back to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/incline_push_up_surface_loop.mp4",
    "posterStoragePath": "exercises/posters/incline_push_up_surface_poster.webp"
  },
  {
    "id": "decline_push_up_surface",
    "displayName": "Flexiones declinadas (pies elevados)",
    "category": "upperPush",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Pectorales",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Controlled descent toward the floor mat keeping core rigid",
      "Pause at bottom",
      "Press"
    ],
    "videoStoragePath": "exercises/videos/decline_push_up_surface_loop.mp4",
    "posterStoragePath": "exercises/posters/decline_push_up_surface_poster.webp"
  },
  {
    "id": "diamond_push_up",
    "displayName": "Flexiones diamante",
    "category": "upperPush",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Pectorales",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Lowering chest toward the diamond hands with elbows tucked close to ribs",
      "Bottom hold",
      "Triceps extension back to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/diamond_push_up_loop.mp4",
    "posterStoragePath": "exercises/posters/diamond_push_up_poster.webp"
  },
  {
    "id": "pike_push_up",
    "displayName": "Flexiones en pica (Hombros)",
    "category": "upperPush",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Deltoides / Hombros",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Bending elbows to lower the top of the head diagonally forward toward the mat",
      "Isometric hold",
      "Vertical shoulder press back to the exact inverted-v starting frame."
    ],
    "videoStoragePath": "exercises/videos/pike_push_up_loop.mp4",
    "posterStoragePath": "exercises/posters/pike_push_up_poster.webp"
  },
  {
    "id": "chair_tricep_dips",
    "displayName": "Fondos de tríceps en silla/banco",
    "category": "upperPush",
    "homeEquipment": "chair_box",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Tríceps",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Bending elbows to 90 degrees to lower hips straight down close to the bench edge",
      "Bottom pause",
      "Pressing through palms to return to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/chair_tricep_dips_loop.mp4",
    "posterStoragePath": "exercises/posters/chair_tricep_dips_poster.webp"
  },
  {
    "id": "dumbbell_floor_press",
    "displayName": "Press de pecho en suelo con mancuernas",
    "category": "upperPush",
    "homeEquipment": "dumbbells",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Pectorales",
    "cameraAngle": "overhead45",
    "technicalCues": [
      "Pressing both hex dumbbells vertically above the chest to full arm extension",
      "Top squeeze",
      "Controlled lowering until triceps gently touch the floor mat"
    ],
    "videoStoragePath": "exercises/videos/dumbbell_floor_press_loop.mp4",
    "posterStoragePath": "exercises/posters/dumbbell_floor_press_poster.webp"
  },
  {
    "id": "dumbbell_shoulder_press",
    "displayName": "Press militar de hombros",
    "category": "upperPush",
    "homeEquipment": "dumbbells",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Deltoides / Hombros",
    "cameraAngle": "overhead45",
    "technicalCues": [
      "Pressing dumbbells overhead until arms are extended",
      "Top isometric pause",
      "Controlled eccentric return to shoulder height"
    ],
    "videoStoragePath": "exercises/videos/dumbbell_shoulder_press_loop.mp4",
    "posterStoragePath": "exercises/posters/dumbbell_shoulder_press_poster.webp"
  },
  {
    "id": "dumbbell_lateral_raise",
    "displayName": "Elevaciones laterales",
    "category": "upperPush",
    "homeEquipment": "dumbbells",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Deltoides / Hombros",
    "cameraAngle": "frontOrtho",
    "technicalCues": [
      "Raising both arms out to the sides until elbows reach shoulder height",
      "Peak contraction hold",
      "Smooth lowering back to the sides"
    ],
    "videoStoragePath": "exercises/videos/dumbbell_lateral_raise_loop.mp4",
    "posterStoragePath": "exercises/posters/dumbbell_lateral_raise_poster.webp"
  },
  {
    "id": "dumbbell_overhead_tricep_ext",
    "displayName": "Extensión de tríceps tras nuca",
    "category": "upperPush",
    "homeEquipment": "dumbbells",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Tríceps",
    "cameraAngle": "overhead45",
    "technicalCues": [
      "Bending elbows to lower the dumbbell behind the head while keeping upper arms vertical",
      "Bottom stretch pause",
      "Extending arms overhead to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/dumbbell_overhead_tricep_ext_loop.mp4",
    "posterStoragePath": "exercises/posters/dumbbell_overhead_tricep_ext_poster.webp"
  },
  {
    "id": "band_chest_push",
    "displayName": "Press de pecho con banda elástica",
    "category": "upperPush",
    "homeEquipment": "resistance_band",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Pectorales",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Pressing both hands straight forward against band tension to full extension",
      "Peak chest squeeze",
      "Controlled return to chest level"
    ],
    "videoStoragePath": "exercises/videos/band_chest_push_loop.mp4",
    "posterStoragePath": "exercises/posters/band_chest_push_poster.webp"
  },
  {
    "id": "superman_back_extension",
    "displayName": "Extensión lumbar Superman",
    "category": "upperPull",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Erectores espinales",
    "cameraAngle": "overhead45",
    "technicalCues": [
      "Simultaneously lifting arms",
      "Isometric hold at the top",
      "Smooth lowering back to the exact starting frame on the mat."
    ],
    "videoStoragePath": "exercises/videos/superman_back_extension_loop.mp4",
    "posterStoragePath": "exercises/posters/superman_back_extension_poster.webp"
  },
  {
    "id": "prone_y_t_w_raises",
    "displayName": "Elevaciones escapulares en suelo",
    "category": "upperPull",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Espalda media / Romboides",
    "cameraAngle": "overhead45",
    "technicalCues": [
      "Retracting shoulder blades and lifting straight arms off the floor in a y-position",
      "Scapular squeeze at the top",
      "Lowering arms back to the mat"
    ],
    "videoStoragePath": "exercises/videos/prone_y_t_w_raises_loop.mp4",
    "posterStoragePath": "exercises/posters/prone_y_t_w_raises_poster.webp"
  },
  {
    "id": "reverse_snow_angels",
    "displayName": "Ángeles de nieve inversos",
    "category": "upperPull",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Deltoides / Hombros",
    "cameraAngle": "overhead45",
    "technicalCues": [
      "Sweeping hovering straight arms in a wide arc from the hips to overhead without touching the floor",
      "Hold overhead",
      "Sweeping back to the hips"
    ],
    "videoStoragePath": "exercises/videos/reverse_snow_angels_loop.mp4",
    "posterStoragePath": "exercises/posters/reverse_snow_angels_poster.webp"
  },
  {
    "id": "sliding_floor_pulldown",
    "displayName": "Jalón deslizante en suelo",
    "category": "upperPull",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Dorsal ancho",
    "cameraAngle": "overhead45",
    "technicalCues": [
      "Pulling elbows down toward the ribs while sliding the upper body forward along the floor",
      "Lat contraction hold",
      "Sliding controlled back to full overhead extension"
    ],
    "videoStoragePath": "exercises/videos/sliding_floor_pulldown_loop.mp4",
    "posterStoragePath": "exercises/posters/sliding_floor_pulldown_poster.webp"
  },
  {
    "id": "table_inverted_row",
    "displayName": "Remo invertido bajo barra baja/estructura",
    "category": "upperPull",
    "homeEquipment": "chair_box",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Dorsal ancho",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Pulling chest up to the horizontal bar while keeping body rigid like a plank",
      "Top squeeze",
      "Controlled lowering to full arm extension"
    ],
    "videoStoragePath": "exercises/videos/table_inverted_row_loop.mp4",
    "posterStoragePath": "exercises/posters/table_inverted_row_poster.webp"
  },
  {
    "id": "pull_up_door_bar",
    "displayName": "Dominadas en barra de puerta",
    "category": "upperPull",
    "homeEquipment": "pull_up_bar",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Dorsal ancho",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Pulling body vertically until chin clears the doorway bar without swinging",
      "Isometric top hold",
      "Controlled descent to dead-hang starting frame."
    ],
    "videoStoragePath": "exercises/videos/pull_up_door_bar_loop.mp4",
    "posterStoragePath": "exercises/posters/pull_up_door_bar_poster.webp"
  },
  {
    "id": "unilateral_row_load",
    "displayName": "Remo a una mano con apoyo en banco/silla",
    "category": "upperPull",
    "homeEquipment": "dumbbells",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Dorsal ancho",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Rowing the dumbbell back toward the hip keeping elbow close to the body",
      "Peak back contraction",
      "Controlled lowering to full arm extension"
    ],
    "videoStoragePath": "exercises/videos/unilateral_row_load_loop.mp4",
    "posterStoragePath": "exercises/posters/unilateral_row_load_poster.webp"
  },
  {
    "id": "band_seated_row",
    "displayName": "Remo sentado con banda elástica",
    "category": "upperPull",
    "homeEquipment": "resistance_band",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Dorsal ancho",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Pulling handles toward the lower ribs while squeezing shoulder blades together",
      "Isometric hold",
      "Extending arms forward to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/band_seated_row_loop.mp4",
    "posterStoragePath": "exercises/posters/band_seated_row_poster.webp"
  },
  {
    "id": "band_face_pull",
    "displayName": "Face Pull con banda para hombro posterior",
    "category": "upperPull",
    "homeEquipment": "resistance_band",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Deltoides / Hombros",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Pulling the band toward the forehead with elbows flared high and external shoulder rotation",
      "Rear delt squeeze",
      "Smooth return to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/band_face_pull_loop.mp4",
    "posterStoragePath": "exercises/posters/band_face_pull_poster.webp"
  },
  {
    "id": "bicep_curl_home",
    "displayName": "Curl de bíceps estricto",
    "category": "upperPull",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Bíceps",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Curling both dumbbells up toward shoulders without moving upper arms",
      "Peak bicep squeeze",
      "Controlled lowering back to full extension"
    ],
    "videoStoragePath": "exercises/videos/bicep_curl_home_loop.mp4",
    "posterStoragePath": "exercises/posters/bicep_curl_home_poster.webp"
  },
  {
    "id": "air_squat",
    "displayName": "Sentadilla clásica al aire",
    "category": "lowerKneeDominant",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Cuádriceps",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Sitting hips back and down until thighs are parallel to the floor while raising arms forward for balance",
      "Bottom pause",
      "Driving through heels back to the exact standing starting frame."
    ],
    "videoStoragePath": "exercises/videos/air_squat_loop.mp4",
    "posterStoragePath": "exercises/posters/air_squat_poster.webp"
  },
  {
    "id": "sumo_squat",
    "displayName": "Sentadilla sumo",
    "category": "lowerKneeDominant",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Cuádriceps",
    "cameraAngle": "frontOrtho",
    "technicalCues": [
      "Lowering hips vertically with knees tracking outward over toes",
      "Pause at parallel depth",
      "Rising smoothly back to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/sumo_squat_loop.mp4",
    "posterStoragePath": "exercises/posters/sumo_squat_poster.webp"
  },
  {
    "id": "wall_sit_isometric",
    "displayName": "Sentadilla isométrica en pared",
    "category": "lowerKneeDominant",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Cuádriceps",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/wall_sit_isometric_loop.mp4",
    "posterStoragePath": "exercises/posters/wall_sit_isometric_poster.webp"
  },
  {
    "id": "forward_lunge",
    "displayName": "Zancada hacia adelante",
    "category": "lowerKneeDominant",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Cuádriceps",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Lowering straight down until both knees form 90-degree angles with back knee hovering above the mat",
      "Bottom hold",
      "Driving through the front heel back to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/forward_lunge_loop.mp4",
    "posterStoragePath": "exercises/posters/forward_lunge_poster.webp"
  },
  {
    "id": "reverse_lunge",
    "displayName": "Zancada inversa",
    "category": "lowerKneeDominant",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Cuádriceps",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Stepping the right leg backward and lowering into a 90-degree lunge",
      "Bottom stability pause",
      "Pushing off the front foot to return to the exact standing starting frame."
    ],
    "videoStoragePath": "exercises/videos/reverse_lunge_loop.mp4",
    "posterStoragePath": "exercises/posters/reverse_lunge_poster.webp"
  },
  {
    "id": "cossack_lateral_lunge",
    "displayName": "Sentadilla lateral (Cosaca)",
    "category": "lowerKneeDominant",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Cuádriceps",
    "cameraAngle": "frontOrtho",
    "technicalCues": [
      "Shifting hips to the right side into a deep single-leg squat while keeping the left leg straight",
      "Bottom pause",
      "Driving back to the centered wide-stance starting frame."
    ],
    "videoStoragePath": "exercises/videos/cossack_lateral_lunge_loop.mp4",
    "posterStoragePath": "exercises/posters/cossack_lateral_lunge_poster.webp"
  },
  {
    "id": "bulgarian_split_squat",
    "displayName": "Sentadilla búlgara en silla/banco",
    "category": "lowerKneeDominant",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Cuádriceps",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Lowering hips until the front thigh is parallel to the floor",
      "Bottom pause",
      "Pressing through the front midfoot to return to the exact top starting frame."
    ],
    "videoStoragePath": "exercises/videos/bulgarian_split_squat_loop.mp4",
    "posterStoragePath": "exercises/posters/bulgarian_split_squat_poster.webp"
  },
  {
    "id": "chair_step_up",
    "displayName": "Subida controlada a silla/cajón",
    "category": "lowerKneeDominant",
    "homeEquipment": "chair_box",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Cuádriceps",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Driving through the elevated right heel to stand tall on top of the box without pushing off the bottom foot",
      "Top balance hold",
      "Controlled lowering of the left foot back to the floor"
    ],
    "videoStoragePath": "exercises/videos/chair_step_up_loop.mp4",
    "posterStoragePath": "exercises/posters/chair_step_up_poster.webp"
  },
  {
    "id": "sissy_squat_assisted",
    "displayName": "Sentadilla Sissy asistida",
    "category": "lowerKneeDominant",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Cuádriceps",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Bending knees forward while leaning torso back in a straight line from knees to shoulders",
      "Deep quad stretch pause",
      "Extending knees to return to the exact upright starting frame."
    ],
    "videoStoragePath": "exercises/videos/sissy_squat_assisted_loop.mp4",
    "posterStoragePath": "exercises/posters/sissy_squat_assisted_poster.webp"
  },
  {
    "id": "goblet_squat_load",
    "displayName": "Sentadilla Goblet con carga al pecho",
    "category": "lowerKneeDominant",
    "homeEquipment": "dumbbells",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Cuádriceps",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Descending into a deep squat with elbows tracking inside the knees and chest proud",
      "Bottom pause",
      "Driving up to the exact standing starting frame."
    ],
    "videoStoragePath": "exercises/videos/goblet_squat_load_loop.mp4",
    "posterStoragePath": "exercises/posters/goblet_squat_load_poster.webp"
  },
  {
    "id": "standing_calf_raise",
    "displayName": "Elevación de talones para gemelos",
    "category": "lowerKneeDominant",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Gemelos y sóleo",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Rising high onto the balls of the feet to maximum plantarflexion",
      "Peak calf contraction hold",
      "Slow lowering back to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/standing_calf_raise_loop.mp4",
    "posterStoragePath": "exercises/posters/standing_calf_raise_poster.webp"
  },
  {
    "id": "glute_bridge",
    "displayName": "Puente de glúteo en suelo",
    "category": "lowerPosteriorChain",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Glúteos",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Driving through heels to lift hips until knees",
      "Peak glute squeeze without overarching lower back",
      "Lowering hips back to the mat"
    ],
    "videoStoragePath": "exercises/videos/glute_bridge_loop.mp4",
    "posterStoragePath": "exercises/posters/glute_bridge_poster.webp"
  },
  {
    "id": "single_leg_glute_bridge",
    "displayName": "Puente de glúteo a una pierna",
    "category": "lowerPosteriorChain",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Glúteos",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Driving through the planted right heel to lift hips while keeping pelvis level and left leg extended",
      "Top hold",
      "Controlled return to the mat"
    ],
    "videoStoragePath": "exercises/videos/single_leg_glute_bridge_loop.mp4",
    "posterStoragePath": "exercises/posters/single_leg_glute_bridge_poster.webp"
  },
  {
    "id": "hip_thrust_couch",
    "displayName": "Hip Thrust apoyado en banco/sofá",
    "category": "lowerPosteriorChain",
    "homeEquipment": "chair_box",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Glúteos",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Extending hips upward until torso is parallel to the floor and shins are vertical with chin tucked",
      "Full glute lock hold",
      "Lowering hips back to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/hip_thrust_couch_loop.mp4",
    "posterStoragePath": "exercises/posters/hip_thrust_couch_poster.webp"
  },
  {
    "id": "single_leg_rdl",
    "displayName": "Peso muerto rumano a una pierna",
    "category": "lowerPosteriorChain",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Glúteos",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Hinging at the hip as the back leg extends straight behind in a t-balance with flat spine",
      "Bottom hamstring stretch pause",
      "Hip extension back to the upright starting frame."
    ],
    "videoStoragePath": "exercises/videos/single_leg_rdl_loop.mp4",
    "posterStoragePath": "exercises/posters/single_leg_rdl_poster.webp"
  },
  {
    "id": "loaded_romanian_deadlift",
    "displayName": "Peso muerto rumano con mancuernas",
    "category": "lowerPosteriorChain",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Erectores espinales",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Pushing hips straight back while sliding dumbbells down the shins with a neutral spine and soft knees",
      "Mid-shin pause",
      "Driving hips forward to the exact standing starting frame."
    ],
    "videoStoragePath": "exercises/videos/loaded_romanian_deadlift_loop.mp4",
    "posterStoragePath": "exercises/posters/loaded_romanian_deadlift_poster.webp"
  },
  {
    "id": "sliding_hamstring_curl",
    "displayName": "Curl femoral deslizante en suelo",
    "category": "lowerPosteriorChain",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Bíceps",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Curling heels inward toward the glutes while lifting hips high",
      "Peak hamstring contraction",
      "Controlled sliding of the heels back out to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/sliding_hamstring_curl_loop.mp4",
    "posterStoragePath": "exercises/posters/sliding_hamstring_curl_poster.webp"
  },
  {
    "id": "donkey_kick_glutes",
    "displayName": "Patada de glúteo en cuadrupedia",
    "category": "lowerPosteriorChain",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Glúteos",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Lifting the right leg with knee bent at 90 degrees pressing the heel toward the ceiling without arching the lower back",
      "Top squeeze",
      "Lowering the knee back to the mat"
    ],
    "videoStoragePath": "exercises/videos/donkey_kick_glutes_loop.mp4",
    "posterStoragePath": "exercises/posters/donkey_kick_glutes_poster.webp"
  },
  {
    "id": "fire_hydrant_hip",
    "displayName": "Abducción de cadera (Fire Hydrant)",
    "category": "lowerPosteriorChain",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Glúteos",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Lifting the bent right knee outward to the side at a 45-to-90 degree angle while keeping hips square",
      "Top hold",
      "Lowering back to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/fire_hydrant_hip_loop.mp4",
    "posterStoragePath": "exercises/posters/fire_hydrant_hip_poster.webp"
  },
  {
    "id": "forearm_plank",
    "displayName": "Plancha abdominal en antebrazos",
    "category": "coreStability",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Abdomen y Core",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/forearm_plank_loop.mp4",
    "posterStoragePath": "exercises/posters/forearm_plank_poster.webp"
  },
  {
    "id": "side_plank",
    "displayName": "Plancha lateral de oblicuos",
    "category": "coreStability",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Oblicuos",
    "cameraAngle": "frontOrtho",
    "technicalCues": [
      "Controlled lowering of the hip slightly toward the mat",
      "Bottom pause",
      "Driving the hip back up to the exact straight-line starting frame."
    ],
    "videoStoragePath": "exercises/videos/side_plank_loop.mp4",
    "posterStoragePath": "exercises/posters/side_plank_poster.webp"
  },
  {
    "id": "plank_shoulder_taps",
    "displayName": "Plancha alta con toques al hombro",
    "category": "coreStability",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Deltoides / Hombros",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/plank_shoulder_taps_loop.mp4",
    "posterStoragePath": "exercises/posters/plank_shoulder_taps_poster.webp"
  },
  {
    "id": "abdominal_crunch",
    "displayName": "Crunch abdominal controlado",
    "category": "coreStability",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Abdomen y Core",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Curling upper spine and shoulder blades off the mat while keeping neck neutral",
      "Peak upper ab contraction",
      "Slow eccentric uncurling back to the exact starting frame."
    ],
    "videoStoragePath": "exercises/videos/abdominal_crunch_loop.mp4",
    "posterStoragePath": "exercises/posters/abdominal_crunch_poster.webp"
  },
  {
    "id": "reverse_crunch_leg_raise",
    "displayName": "Crunch inverso / Elevación de pelvis",
    "category": "coreStability",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Abdomen y Core",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Curling pelvis and lower back slightly off the mat bringing knees toward the chest",
      "Isometric hold",
      "Controlled lowering of the pelvis back to the exact tabletop starting frame."
    ],
    "videoStoragePath": "exercises/videos/reverse_crunch_leg_raise_loop.mp4",
    "posterStoragePath": "exercises/posters/reverse_crunch_leg_raise_poster.webp"
  },
  {
    "id": "bicycle_crunch",
    "displayName": "Crunch bicicleta alterno",
    "category": "coreStability",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Abdomen y Core",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/bicycle_crunch_loop.mp4",
    "posterStoragePath": "exercises/posters/bicycle_crunch_poster.webp"
  },
  {
    "id": "russian_twist",
    "displayName": "Giros rusos sentado",
    "category": "coreStability",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Oblicuos",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/russian_twist_loop.mp4",
    "posterStoragePath": "exercises/posters/russian_twist_poster.webp"
  },
  {
    "id": "hollow_body_hold",
    "displayName": "Hollow Body isométrico",
    "category": "coreStability",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Core y abdominales",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/hollow_body_hold_loop.mp4",
    "posterStoragePath": "exercises/posters/hollow_body_hold_poster.webp"
  },
  {
    "id": "dead_bug_core",
    "displayName": "Dead Bug (Estabilidad lumbopélvica)",
    "category": "coreStability",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Abdomen y Core",
    "cameraAngle": "overhead45",
    "technicalCues": [
      "Slowly extending the right leg straight and left arm overhead to hover above the floor while keeping the lower back glued to the mat",
      "Hold",
      "Returning both limbs to the exact tabletop starting frame."
    ],
    "videoStoragePath": "exercises/videos/dead_bug_core_loop.mp4",
    "posterStoragePath": "exercises/posters/dead_bug_core_poster.webp"
  },
  {
    "id": "bird_dog_stability",
    "displayName": "Bird Dog en cuadrupedia",
    "category": "coreStability",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Erectores espinales",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Simultaneously extending the right arm straight forward and left leg straight back parallel to the floor without hip rotation",
      "Horizontal hold",
      "Returning hand and knee to the exact quadruped starting frame."
    ],
    "videoStoragePath": "exercises/videos/bird_dog_stability_loop.mp4",
    "posterStoragePath": "exercises/posters/bird_dog_stability_poster.webp"
  },
  {
    "id": "jumping_jacks",
    "displayName": "Saltos de tijera clásicos",
    "category": "cardioMetabolic",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": false,
    "primaryMuscle": "Deltoides / Hombros",
    "cameraAngle": "overhead45",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/jumping_jacks_loop.mp4",
    "posterStoragePath": "exercises/posters/jumping_jacks_poster.webp"
  },
  {
    "id": "low_impact_step_jacks",
    "displayName": "Jumping Jacks silenciosos sin salto",
    "category": "cardioMetabolic",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Acondicionamiento cardiovascular",
    "cameraAngle": "overhead45",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/low_impact_step_jacks_loop.mp4",
    "posterStoragePath": "exercises/posters/low_impact_step_jacks_poster.webp"
  },
  {
    "id": "high_knees_run",
    "displayName": "Skipping (Rodillas arriba)",
    "category": "cardioMetabolic",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": false,
    "primaryMuscle": "Abdomen y Core",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/high_knees_run_loop.mp4",
    "posterStoragePath": "exercises/posters/high_knees_run_poster.webp"
  },
  {
    "id": "mountain_climbers",
    "displayName": "Escaladores dinámicos en plancha",
    "category": "cardioMetabolic",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": false,
    "primaryMuscle": "Deltoides / Hombros",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/mountain_climbers_loop.mp4",
    "posterStoragePath": "exercises/posters/mountain_climbers_poster.webp"
  },
  {
    "id": "burpee_standard",
    "displayName": "Burpee completo",
    "category": "cardioMetabolic",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": false,
    "primaryMuscle": "Acondicionamiento cardiovascular",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/burpee_standard_loop.mp4",
    "posterStoragePath": "exercises/posters/burpee_standard_poster.webp"
  },
  {
    "id": "burpee_no_jump_silent",
    "displayName": "Burpee silencioso sin impacto (Especial Pisos)",
    "category": "cardioMetabolic",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Acondicionamiento cardiovascular",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/burpee_no_jump_silent_loop.mp4",
    "posterStoragePath": "exercises/posters/burpee_no_jump_silent_poster.webp"
  },
  {
    "id": "squat_jump_explosive",
    "displayName": "Sentadilla con salto pliométrico",
    "category": "cardioMetabolic",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": false,
    "primaryMuscle": "Cuádriceps",
    "cameraAngle": "threeQuarter45",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/squat_jump_explosive_loop.mp4",
    "posterStoragePath": "exercises/posters/squat_jump_explosive_poster.webp"
  },
  {
    "id": "skater_jumps",
    "displayName": "Saltos laterales de patinador",
    "category": "cardioMetabolic",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": false,
    "primaryMuscle": "Glúteos",
    "cameraAngle": "frontOrtho",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/skater_jumps_loop.mp4",
    "posterStoragePath": "exercises/posters/skater_jumps_poster.webp"
  },
  {
    "id": "inchworm_walkout",
    "displayName": "Caminata de gusano (Inchworm)",
    "category": "cardioMetabolic",
    "homeEquipment": "bodyweight",
    "isSilentApartmentFriendly": true,
    "primaryMuscle": "Isquiotibiales",
    "cameraAngle": "sideProfile90",
    "technicalCues": [
      "Controla la fase de bajada manteniendo el core activo",
      "Pausa breve en el punto de máxima tensión",
      "Empuja o tracciona de forma fluida hasta la postura inicial"
    ],
    "videoStoragePath": "exercises/videos/inchworm_walkout_loop.mp4",
    "posterStoragePath": "exercises/posters/inchworm_walkout_poster.webp"
  }
];
