import React, { useEffect, useMemo, useRef, useState } from 'react';
import { View, Text, Pressable, StyleSheet, Platform } from 'react-native';
import * as THREE from 'three';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
import { Play, Pause, RotateCcw, Eye, Volume2, VolumeX } from 'lucide-react';
import { Palette, Radii, Fonts } from '../theme/palette';
import { Exercise } from '../types/models';
import { resolveTechnicalGuide } from '../engines/progressionEngine';

type ExerciseAnimationType =
  | 'squat'
  | 'lunge'
  | 'rdl'
  | 'pushup'
  | 'press'
  | 'row'
  | 'lateralRaise'
  | 'curl'
  | 'plank'
  | 'mountainClimber'
  | 'gluteBridge'
  | 'calfRaise';

type CameraPreset = 'threeQuarter' | 'side' | 'front';

interface Exercise3DViewerProps {
  exercise: Exercise;
  targetRepsOrSeconds: number;
  isSilentMode: boolean;
  isSetTimerRunning: boolean;
  setElapsedSeconds: number;
  onToggleSetTimer: () => void;
  onResetSetTimer: () => void;
  onAutoCompleteTimedSet?: () => void;
}

const CAMERA_TARGETS: Record<CameraPreset, { pos: [number, number, number]; look: [number, number, number] }> = {
  threeQuarter: { pos: [2.25, 1.65, 2.55], look: [0, 0.92, 0] },
  side: { pos: [3.1, 1.35, 0.15], look: [0, 0.88, 0] },
  front: { pos: [0.1, 1.55, 3.0], look: [0, 0.95, 0] },
};

// Pre-allocated vectors outside render loop (zero GC in tick)
const _camTargetPos = new THREE.Vector3();
const _camLookAt = new THREE.Vector3();

function detectExerciseAnimation(exercise: Exercise): ExerciseAnimationType {
  const text = `${exercise.id} ${exercise.name}`.toLowerCase();
  if (text.includes('mountain') || text.includes('escalador') || text.includes('climber')) return 'mountainClimber';
  if (text.includes('puente') || text.includes('bridge') || text.includes('hip thrust')) return 'gluteBridge';
  if (text.includes('plancha') || text.includes('plank') || text.includes('dead bug') || text.includes('isométric') && exercise.metricUnit === 'seconds') return 'plank';
  if (text.includes('talon') || text.includes('gemelo') || text.includes('calf')) return 'calfRaise';
  if (text.includes('búlgar') || text.includes('bulgar') || text.includes('zancada') || text.includes('lunge') || text.includes('step_up')) return 'lunge';
  if (text.includes('peso muerto') || text.includes('deadlift') || text.includes('rumano') || text.includes('hinge') || text.includes('buenos días')) return 'rdl';
  if (text.includes('flexion') || text.includes('push') || text.includes('fondos') || text.includes('dip')) return 'pushup';
  if (text.includes('militar') || text.includes('press') || text.includes('hombro')) return 'press';
  if (text.includes('remo') || text.includes('row') || text.includes('espalda') || text.includes('pull')) return 'row';
  if (text.includes('lateral') || text.includes('pájaro') || text.includes('vuelo')) return 'lateralRaise';
  if (text.includes('curl') || text.includes('bíceps') || text.includes('biceps')) return 'curl';
  if (text.includes('sentadilla') || text.includes('squat') || text.includes('goblet')) return 'squat';
  if (exercise.metricUnit === 'seconds') return 'plank';
  return 'squat';
}

function getHighlightedGroups(animType: ExerciseAnimationType): Set<string> {
  switch (animType) {
    case 'squat':
    case 'lunge':
      return new Set(['thighL', 'thighR', 'pelvis']);
    case 'rdl':
    case 'gluteBridge':
      return new Set(['pelvis', 'thighL', 'thighR', 'torso']);
    case 'calfRaise':
      return new Set(['calfL', 'calfR']);
    case 'pushup':
      return new Set(['chest', 'upperArmL', 'upperArmR', 'torso']);
    case 'press':
    case 'lateralRaise':
      return new Set(['shoulderL', 'shoulderR', 'upperArmL', 'upperArmR']);
    case 'row':
      return new Set(['torso', 'upperArmL', 'upperArmR', 'shoulderL', 'shoulderR']);
    case 'curl':
      return new Set(['upperArmL', 'upperArmR', 'forearmL', 'forearmR']);
    case 'plank':
    case 'mountainClimber':
      return new Set(['torso', 'chest', 'pelvis']);
  }
}

interface AthleteRig {
  root: THREE.Group;
  pelvis: THREE.Group;
  torso: THREE.Group;
  head: THREE.Group;
  shoulderL: THREE.Group;
  shoulderR: THREE.Group;
  elbowL: THREE.Group;
  elbowR: THREE.Group;
  hipL: THREE.Group;
  hipR: THREE.Group;
  kneeL: THREE.Group;
  kneeR: THREE.Group;
  dumbbellL: THREE.Group;
  dumbbellR: THREE.Group;
  bench: THREE.Group;
  partMeshes: Record<string, THREE.Mesh[]>;
}

function buildDumbbell(metalMat: THREE.Material, plateMat: THREE.Material): THREE.Group {
  const g = new THREE.Group();
  const handle = new THREE.Mesh(new THREE.CylinderGeometry(0.018, 0.018, 0.24, 12), metalMat);
  handle.rotation.z = Math.PI / 2;
  g.add(handle);

  const plateGeo = new THREE.CylinderGeometry(0.068, 0.068, 0.055, 6);
  const leftPlate = new THREE.Mesh(plateGeo, plateMat);
  leftPlate.rotation.z = Math.PI / 2;
  leftPlate.position.x = -0.105;
  leftPlate.castShadow = true;
  g.add(leftPlate);

  const rightPlate = new THREE.Mesh(plateGeo, plateMat);
  rightPlate.rotation.z = Math.PI / 2;
  rightPlate.position.x = 0.105;
  rightPlate.castShadow = true;
  g.add(rightPlate);

  return g;
}

function createAthleteRig(
  bodyMat: THREE.MeshStandardMaterial,
  jointMat: THREE.MeshStandardMaterial,
  accentMat: THREE.MeshStandardMaterial,
  metalMat: THREE.MeshStandardMaterial,
  plateMat: THREE.MeshStandardMaterial
): AthleteRig {
  const root = new THREE.Group();
  const partMeshes: Record<string, THREE.Mesh[]> = {};
  const track = (key: string, mesh: THREE.Mesh) => {
    mesh.castShadow = true;
    mesh.receiveShadow = true;
    if (!partMeshes[key]) partMeshes[key] = [];
    partMeshes[key].push(mesh);
    return mesh;
  };

  // Pelvis (root pivot of body)
  const pelvis = new THREE.Group();
  pelvis.position.set(0, 0.94, 0);
  root.add(pelvis);

  const pelvisMesh = track(
    'pelvis',
    new THREE.Mesh(new THREE.BoxGeometry(0.32, 0.15, 0.19), bodyMat.clone())
  );
  pelvis.add(pelvisMesh);

  // Torso (anchored at top of pelvis)
  const torso = new THREE.Group();
  torso.position.set(0, 0.08, 0);
  pelvis.add(torso);

  const abdomenMesh = track(
    'torso',
    new THREE.Mesh(new THREE.CylinderGeometry(0.145, 0.125, 0.24, 14), bodyMat.clone())
  );
  abdomenMesh.position.set(0, 0.13, 0);
  torso.add(abdomenMesh);

  const chestMesh = track(
    'chest',
    new THREE.Mesh(new THREE.BoxGeometry(0.38, 0.24, 0.21), bodyMat.clone())
  );
  chestMesh.position.set(0, 0.34, 0.01);
  torso.add(chestMesh);

  // Spine trim accent
  const spineAccent = new THREE.Mesh(new THREE.BoxGeometry(0.05, 0.32, 0.04), accentMat);
  spineAccent.position.set(0, 0.26, -0.1);
  torso.add(spineAccent);

  // Neck & Head
  const head = new THREE.Group();
  head.position.set(0, 0.49, 0);
  torso.add(head);

  const neckMesh = new THREE.Mesh(new THREE.CylinderGeometry(0.05, 0.058, 0.09, 12), jointMat);
  neckMesh.position.set(0, 0.04, 0);
  head.add(neckMesh);

  const cranium = new THREE.Mesh(new THREE.SphereGeometry(0.115, 18, 16), bodyMat);
  cranium.scale.set(0.92, 1.08, 0.98);
  cranium.position.set(0, 0.17, 0);
  cranium.castShadow = true;
  head.add(cranium);

  const visor = new THREE.Mesh(new THREE.BoxGeometry(0.16, 0.042, 0.04), accentMat);
  visor.position.set(0, 0.18, 0.095);
  head.add(visor);

  // Arms helper
  const makeArm = (side: -1 | 1) => {
    const keyS = side === -1 ? 'shoulderL' : 'shoulderR';
    const keyU = side === -1 ? 'upperArmL' : 'upperArmR';
    const keyF = side === -1 ? 'forearmL' : 'forearmR';

    const shoulder = new THREE.Group();
    shoulder.position.set(side * 0.24, 0.41, 0);
    torso.add(shoulder);

    const shoulderCap = track(
      keyS,
      new THREE.Mesh(new THREE.SphereGeometry(0.068, 14, 14), bodyMat.clone())
    );
    shoulder.add(shoulderCap);

    const upperArm = track(
      keyU,
      new THREE.Mesh(new THREE.CapsuleGeometry(0.048, 0.22, 8, 12), bodyMat.clone())
    );
    upperArm.position.set(0, -0.15, 0);
    shoulder.add(upperArm);

    const elbow = new THREE.Group();
    elbow.position.set(0, -0.3, 0);
    shoulder.add(elbow);

    const elbowJoint = new THREE.Mesh(new THREE.SphereGeometry(0.044, 12, 12), jointMat);
    elbow.add(elbowJoint);

    const forearm = track(
      keyF,
      new THREE.Mesh(new THREE.CapsuleGeometry(0.04, 0.2, 8, 12), bodyMat.clone())
    );
    forearm.position.set(0, -0.14, 0);
    elbow.add(forearm);

    const hand = new THREE.Mesh(new THREE.SphereGeometry(0.042, 10, 10), jointMat);
    hand.position.set(0, -0.28, 0);
    elbow.add(hand);

    const dumbbell = buildDumbbell(metalMat, plateMat);
    dumbbell.position.set(0, -0.29, 0.02);
    elbow.add(dumbbell);

    return { shoulder, elbow, dumbbell };
  };

  const leftArm = makeArm(-1);
  const rightArm = makeArm(1);

  // Legs helper
  const makeLeg = (side: -1 | 1) => {
    const keyT = side === -1 ? 'thighL' : 'thighR';
    const keyC = side === -1 ? 'calfL' : 'calfR';

    const hip = new THREE.Group();
    hip.position.set(side * 0.11, -0.05, 0);
    pelvis.add(hip);

    const hipJoint = new THREE.Mesh(new THREE.SphereGeometry(0.062, 12, 12), jointMat);
    hip.add(hipJoint);

    const thigh = track(
      keyT,
      new THREE.Mesh(new THREE.CapsuleGeometry(0.066, 0.31, 8, 12), bodyMat.clone())
    );
    thigh.position.set(0, -0.22, 0);
    hip.add(thigh);

    const knee = new THREE.Group();
    knee.position.set(0, -0.43, 0);
    hip.add(knee);

    const kneeJoint = new THREE.Mesh(new THREE.SphereGeometry(0.052, 12, 12), jointMat);
    knee.add(kneeJoint);

    const calf = track(
      keyC,
      new THREE.Mesh(new THREE.CapsuleGeometry(0.05, 0.3, 8, 12), bodyMat.clone())
    );
    calf.position.set(0, -0.21, 0);
    knee.add(calf);

    const shoe = new THREE.Mesh(new THREE.BoxGeometry(0.11, 0.07, 0.22), jointMat);
    shoe.position.set(0, -0.42, 0.05);
    shoe.castShadow = true;
    knee.add(shoe);

    return { hip, knee };
  };

  const leftLeg = makeLeg(-1);
  const rightLeg = makeLeg(1);

  // Procedural training bench prop (for Bulgarian split squat / dips)
  const bench = new THREE.Group();
  const benchPad = new THREE.Mesh(new THREE.BoxGeometry(0.55, 0.08, 0.34), plateMat);
  benchPad.position.set(0, 0.42, -0.68);
  benchPad.castShadow = true;
  benchPad.receiveShadow = true;
  bench.add(benchPad);

  const legGeo = new THREE.BoxGeometry(0.05, 0.42, 0.05);
  [-0.22, 0.22].forEach((bx) => {
    const post = new THREE.Mesh(legGeo, metalMat);
    post.position.set(bx, 0.21, -0.68);
    bench.add(post);
  });
  bench.visible = false;
  root.add(bench);

  return {
    root,
    pelvis,
    torso,
    head,
    shoulderL: leftArm.shoulder,
    shoulderR: rightArm.shoulder,
    elbowL: leftArm.elbow,
    elbowR: rightArm.elbow,
    hipL: leftLeg.hip,
    hipR: rightLeg.hip,
    kneeL: leftLeg.knee,
    kneeR: rightLeg.knee,
    dumbbellL: leftArm.dumbbell,
    dumbbellR: rightArm.dumbbell,
    bench,
    partMeshes,
  };
}

function resetRigPose(rig: AthleteRig) {
  rig.pelvis.position.set(0, 0.94, 0);
  rig.pelvis.rotation.set(0, 0, 0);
  rig.torso.rotation.set(0, 0, 0);
  rig.head.rotation.set(0, 0, 0);
  rig.shoulderL.rotation.set(0, 0, 0.08);
  rig.shoulderR.rotation.set(0, 0, -0.08);
  rig.elbowL.rotation.set(0, 0, 0);
  rig.elbowR.rotation.set(0, 0, 0);
  rig.hipL.rotation.set(0, 0, 0);
  rig.hipR.rotation.set(0, 0, 0);
  rig.kneeL.rotation.set(0, 0, 0);
  rig.kneeR.rotation.set(0, 0, 0);
}

/**
 * Evaluates biomechanical pose for progress p in [0, 1] (0 = start/top, 1 = bottom/peak contraction)
 */
function applyKinematics(rig: AthleteRig, animType: ExerciseAnimationType, p: number, timeSec: number) {
  resetRigPose(rig);
  const s = THREE.MathUtils.smoothstep(p, 0, 1);

  switch (animType) {
    case 'squat': {
      rig.pelvis.position.y = THREE.MathUtils.lerp(0.94, 0.56, s);
      rig.pelvis.position.z = THREE.MathUtils.lerp(0, -0.14, s);
      rig.torso.rotation.x = THREE.MathUtils.lerp(0.06, 0.38, s);
      rig.hipL.rotation.x = THREE.MathUtils.lerp(-0.04, -1.35, s);
      rig.hipR.rotation.x = THREE.MathUtils.lerp(-0.04, -1.35, s);
      rig.hipL.rotation.z = -0.12;
      rig.hipR.rotation.z = 0.12;
      rig.kneeL.rotation.x = THREE.MathUtils.lerp(0.08, 1.55, s);
      rig.kneeR.rotation.x = THREE.MathUtils.lerp(0.08, 1.55, s);
      rig.shoulderL.rotation.x = THREE.MathUtils.lerp(-0.3, -1.15, s);
      rig.shoulderR.rotation.x = THREE.MathUtils.lerp(-0.3, -1.15, s);
      rig.elbowL.rotation.x = THREE.MathUtils.lerp(-0.6, -0.85, s);
      rig.elbowR.rotation.x = THREE.MathUtils.lerp(-0.6, -0.85, s);
      break;
    }
    case 'lunge': {
      rig.pelvis.position.y = THREE.MathUtils.lerp(0.92, 0.58, s);
      rig.torso.rotation.x = THREE.MathUtils.lerp(0.08, 0.22, s);
      // Front leg (left)
      rig.hipL.rotation.x = THREE.MathUtils.lerp(-0.35, -1.25, s);
      rig.kneeL.rotation.x = THREE.MathUtils.lerp(0.45, 1.4, s);
      // Back leg (right)
      rig.hipR.rotation.x = THREE.MathUtils.lerp(0.45, 0.65, s);
      rig.kneeR.rotation.x = THREE.MathUtils.lerp(0.4, 1.35, s);
      rig.shoulderL.rotation.z = 0.15;
      rig.shoulderR.rotation.z = -0.15;
      break;
    }
    case 'rdl': {
      rig.pelvis.position.y = THREE.MathUtils.lerp(0.94, 0.84, s);
      rig.pelvis.position.z = THREE.MathUtils.lerp(0, -0.22, s);
      rig.torso.rotation.x = THREE.MathUtils.lerp(0.05, 1.18, s);
      rig.head.rotation.x = THREE.MathUtils.lerp(0, -0.45, s);
      rig.hipL.rotation.x = THREE.MathUtils.lerp(-0.04, -0.28, s);
      rig.hipR.rotation.x = THREE.MathUtils.lerp(-0.04, -0.28, s);
      rig.kneeL.rotation.x = THREE.MathUtils.lerp(0.1, 0.35, s);
      rig.kneeR.rotation.x = THREE.MathUtils.lerp(0.1, 0.35, s);
      rig.shoulderL.rotation.x = THREE.MathUtils.lerp(-0.08, -1.12, s);
      rig.shoulderR.rotation.x = THREE.MathUtils.lerp(-0.08, -1.12, s);
      break;
    }
    case 'pushup': {
      const bodyTilt = THREE.MathUtils.lerp(1.24, 1.48, s);
      rig.pelvis.position.set(0, THREE.MathUtils.lerp(0.48, 0.24, s), -0.15);
      rig.pelvis.rotation.x = bodyTilt;
      rig.torso.rotation.x = 0.05;
      rig.head.rotation.x = -0.65;
      rig.shoulderL.rotation.x = THREE.MathUtils.lerp(-1.35, -0.65, s);
      rig.shoulderR.rotation.x = THREE.MathUtils.lerp(-1.35, -0.65, s);
      rig.shoulderL.rotation.z = THREE.MathUtils.lerp(0.18, 0.65, s);
      rig.shoulderR.rotation.z = THREE.MathUtils.lerp(-0.18, -0.65, s);
      rig.elbowL.rotation.x = THREE.MathUtils.lerp(-0.15, -1.45, s);
      rig.elbowR.rotation.x = THREE.MathUtils.lerp(-0.15, -1.45, s);
      break;
    }
    case 'press': {
      rig.torso.rotation.x = -0.04;
      rig.shoulderL.rotation.x = THREE.MathUtils.lerp(-1.25, -2.95, s);
      rig.shoulderR.rotation.x = THREE.MathUtils.lerp(-1.25, -2.95, s);
      rig.shoulderL.rotation.z = THREE.MathUtils.lerp(0.42, 0.14, s);
      rig.shoulderR.rotation.z = THREE.MathUtils.lerp(-0.42, -0.14, s);
      rig.elbowL.rotation.x = THREE.MathUtils.lerp(-1.55, -0.12, s);
      rig.elbowR.rotation.x = THREE.MathUtils.lerp(-1.55, -0.12, s);
      break;
    }
    case 'row': {
      rig.pelvis.position.y = 0.86;
      rig.torso.rotation.x = 0.85;
      rig.head.rotation.x = -0.35;
      rig.hipL.rotation.x = -0.22;
      rig.hipR.rotation.x = -0.22;
      rig.kneeL.rotation.x = 0.35;
      rig.kneeR.rotation.x = 0.35;
      rig.shoulderL.rotation.x = THREE.MathUtils.lerp(-0.85, 0.45, s);
      rig.shoulderR.rotation.x = THREE.MathUtils.lerp(-0.85, 0.45, s);
      rig.elbowL.rotation.x = THREE.MathUtils.lerp(-0.15, -1.35, s);
      rig.elbowR.rotation.x = THREE.MathUtils.lerp(-0.15, -1.35, s);
      break;
    }
    case 'lateralRaise': {
      rig.shoulderL.rotation.z = THREE.MathUtils.lerp(0.12, 1.42, s);
      rig.shoulderR.rotation.z = THREE.MathUtils.lerp(-0.12, -1.42, s);
      rig.elbowL.rotation.x = -0.22;
      rig.elbowR.rotation.x = -0.22;
      break;
    }
    case 'curl': {
      rig.shoulderL.rotation.x = -0.08;
      rig.shoulderR.rotation.x = -0.08;
      rig.elbowL.rotation.x = THREE.MathUtils.lerp(-0.18, -2.1, s);
      rig.elbowR.rotation.x = THREE.MathUtils.lerp(-0.18, -2.1, s);
      break;
    }
    case 'plank': {
      const breathe = Math.sin(timeSec * 2.4) * 0.014;
      rig.pelvis.position.set(0, 0.34 + breathe, -0.18);
      rig.pelvis.rotation.x = 1.46;
      rig.head.rotation.x = -0.5;
      rig.shoulderL.rotation.x = -1.45;
      rig.shoulderR.rotation.x = -1.45;
      rig.elbowL.rotation.x = -1.35;
      rig.elbowR.rotation.x = -1.35;
      break;
    }
    case 'mountainClimber': {
      const alt = Math.sin(timeSec * 5.2);
      rig.pelvis.position.set(0, 0.44, -0.14);
      rig.pelvis.rotation.x = 1.28;
      rig.head.rotation.x = -0.55;
      rig.shoulderL.rotation.x = -1.35;
      rig.shoulderR.rotation.x = -1.35;
      rig.hipL.rotation.x = THREE.MathUtils.clamp(-alt * 1.1, -1.2, 0.15);
      rig.kneeL.rotation.x = THREE.MathUtils.clamp(alt * 1.4, 0.1, 1.5);
      rig.hipR.rotation.x = THREE.MathUtils.clamp(alt * 1.1, -1.2, 0.15);
      rig.kneeR.rotation.x = THREE.MathUtils.clamp(-alt * 1.4, 0.1, 1.5);
      break;
    }
    case 'gluteBridge': {
      rig.pelvis.position.set(0, THREE.MathUtils.lerp(0.14, 0.42, s), -0.1);
      rig.pelvis.rotation.x = THREE.MathUtils.lerp(-1.55, -1.15, s);
      rig.torso.rotation.x = THREE.MathUtils.lerp(0, -0.35, s);
      rig.hipL.rotation.x = THREE.MathUtils.lerp(-1.15, -0.45, s);
      rig.hipR.rotation.x = THREE.MathUtils.lerp(-1.15, -0.45, s);
      rig.kneeL.rotation.x = THREE.MathUtils.lerp(1.95, 1.45, s);
      rig.kneeR.rotation.x = THREE.MathUtils.lerp(1.95, 1.45, s);
      break;
    }
    case 'calfRaise': {
      rig.pelvis.position.y = THREE.MathUtils.lerp(0.94, 1.07, s);
      rig.shoulderL.rotation.z = 0.12;
      rig.shoulderR.rotation.z = -0.12;
      break;
    }
  }
}

export const Exercise3DViewer: React.FC<Exercise3DViewerProps> = ({
  exercise,
  targetRepsOrSeconds,
  isSilentMode,
  isSetTimerRunning,
  setElapsedSeconds,
  onToggleSetTimer,
  onResetSetTimer,
  onAutoCompleteTimedSet,
}) => {
  const mountRef = useRef<HTMLDivElement | null>(null);
  const [cameraPreset, setCameraPreset] = useState<CameraPreset>('threeQuarter');
  const [soundEnabled, setSoundEnabled] = useState(!isSilentMode);
  const [phaseLabel, setPhaseLabel] = useState('Listo · Vista previa 3D');
  const [tempoRepCount, setTempoRepCount] = useState(0);

  const guide = useMemo(() => resolveTechnicalGuide(exercise), [exercise]);
  const animType = useMemo(() => detectExerciseAnimation(exercise), [exercise]);
  const isTimed = exercise.metricUnit === 'seconds';
  const hasDumbbells = exercise.equipmentType !== 'bodyweight';

  // Refs to avoid tearing down WebGL on React state updates
  const animTypeRef = useRef(animType);
  const hasDumbbellsRef = useRef(hasDumbbells);
  const cameraPresetRef = useRef(cameraPreset);
  const tempoRef = useRef({
    ecc: Math.max(1, guide.tempoEccentricSeconds),
    iso: Math.max(0.5, guide.tempoIsometricSeconds),
    con: Math.max(1, guide.tempoConcentricSeconds),
  });
  const runningRef = useRef(isSetTimerRunning);
  const soundEnabledRef = useRef(soundEnabled && !isSilentMode);
  const audioCtxRef = useRef<AudioContext | null>(null);

  useEffect(() => {
    animTypeRef.current = animType;
  }, [animType]);

  useEffect(() => {
    hasDumbbellsRef.current = hasDumbbells;
  }, [hasDumbbells]);

  useEffect(() => {
    cameraPresetRef.current = cameraPreset;
  }, [cameraPreset]);

  useEffect(() => {
    tempoRef.current = {
      ecc: Math.max(1, guide.tempoEccentricSeconds),
      iso: Math.max(0.5, guide.tempoIsometricSeconds),
      con: Math.max(1, guide.tempoConcentricSeconds),
    };
  }, [guide]);

  useEffect(() => {
    runningRef.current = isSetTimerRunning;
  }, [isSetTimerRunning]);

  useEffect(() => {
    soundEnabledRef.current = soundEnabled && !isSilentMode;
  }, [soundEnabled, isSilentMode]);

  // Reset rep counter when exercise or reset changes
  useEffect(() => {
    if (setElapsedSeconds === 0) {
      setTempoRepCount(0);
    }
  }, [setElapsedSeconds, exercise.id]);

  // Notify when timed exercise hits target seconds
  useEffect(() => {
    if (
      isTimed &&
      isSetTimerRunning &&
      setElapsedSeconds > 0 &&
      setElapsedSeconds >= targetRepsOrSeconds &&
      onAutoCompleteTimedSet
    ) {
      onAutoCompleteTimedSet();
    }
  }, [isTimed, isSetTimerRunning, setElapsedSeconds, targetRepsOrSeconds, onAutoCompleteTimedSet]);

  const playSoftPulse = (high: boolean) => {
    if (!soundEnabledRef.current || Platform.OS !== 'web') return;
    try {
      const AudioCtx =
        window.AudioContext ||
        (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
      if (!AudioCtx) return;
      if (!audioCtxRef.current) audioCtxRef.current = new AudioCtx();
      const ctx = audioCtxRef.current;
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = 'sine';
      osc.frequency.value = high ? 620 : 410;
      gain.gain.setValueAtTime(0.06, ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.07);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start();
      osc.stop(ctx.currentTime + 0.08);
    } catch {
      // Ignore audio restrictions
    }
  };

  // Mount Three.js scene ONCE
  useEffect(() => {
    if (Platform.OS !== 'web' || !mountRef.current) return;
    const container = mountRef.current;

    const isSoftwareGl = (() => {
      const probe = document.createElement('canvas');
      const gl = probe.getContext('webgl2');
      if (!gl) return true;
      const ext = gl.getExtension('WEBGL_debug_renderer_info');
      const param = ext ? ext.UNMASKED_RENDERER_WEBGL : gl.RENDERER;
      const gpu = String(gl.getParameter(param));
      gl.getExtension('WEBGL_lose_context')?.loseContext();
      return /SwiftShader|llvmpipe|softpipe|Software|Basic Render/i.test(gpu);
    })();

    const width = Math.max(280, container.clientWidth || 520);
    const height = Math.max(240, container.clientHeight || 290);

    const scene = new THREE.Scene();
    scene.background = new THREE.Color(0x0b0b0e);
    scene.fog = new THREE.FogExp2(0x0b0b0e, 0.085);

    const camera = new THREE.PerspectiveCamera(40, width / height, 0.1, 40);
    camera.position.set(2.25, 1.65, 2.55);
    camera.lookAt(0, 0.92, 0);

    const renderer = new THREE.WebGLRenderer({
      antialias: !isSoftwareGl,
      powerPreference: 'high-performance',
    });
    renderer.outputColorSpace = THREE.SRGBColorSpace;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.12;
    renderer.setPixelRatio(isSoftwareGl ? 1 : Math.min(window.devicePixelRatio, 2));
    renderer.setSize(width, height);
    renderer.shadowMap.enabled = !isSoftwareGl;
    renderer.shadowMap.type = THREE.PCFSoftShadowMap;

    container.innerHTML = '';
    renderer.domElement.style.width = '100%';
    renderer.domElement.style.height = '100%';
    renderer.domElement.style.display = 'block';
    container.appendChild(renderer.domElement);

    // Mandatory studio environment map on every device
    const pmremGenerator = new THREE.PMREMGenerator(renderer);
    const envRT = pmremGenerator.fromScene(new RoomEnvironment(), 0.04);
    scene.environment = envRT.texture;
    pmremGenerator.dispose();

    // 3-Point Warm/Cool Studio Rig
    const hemi = new THREE.HemisphereLight(0xd8dce8, 0x261216, 0.85);
    scene.add(hemi);

    const keyLight = new THREE.DirectionalLight(0xfff1e0, 2.2);
    keyLight.position.set(3.2, 5.2, 3.6);
    keyLight.castShadow = !isSoftwareGl;
    keyLight.shadow.mapSize.width = 1024;
    keyLight.shadow.mapSize.height = 1024;
    keyLight.shadow.camera.near = 0.5;
    keyLight.shadow.camera.far = 14;
    keyLight.shadow.camera.left = -2.2;
    keyLight.shadow.camera.right = 2.2;
    keyLight.shadow.camera.top = 2.5;
    keyLight.shadow.camera.bottom = -1.5;
    keyLight.shadow.bias = -0.0005;
    keyLight.shadow.normalBias = 0.02;
    scene.add(keyLight);

    const rimLight = new THREE.DirectionalLight(0xe63946, 1.35);
    rimLight.position.set(-3.0, 2.8, -2.5);
    scene.add(rimLight);

    // Studio floor + procedural training mat + grounded contact shadow
    const floor = new THREE.Mesh(
      new THREE.CircleGeometry(6, 48),
      new THREE.MeshStandardMaterial({
        color: 0x111217,
        roughness: 0.88,
        metalness: 0.1,
      })
    );
    floor.rotation.x = -Math.PI / 2;
    floor.receiveShadow = true;
    scene.add(floor);

    const matMesh = new THREE.Mesh(
      new THREE.BoxGeometry(1.75, 0.022, 1.25),
      new THREE.MeshStandardMaterial({
        color: 0x191b22,
        roughness: 0.92,
        metalness: 0.04,
        polygonOffset: true,
        polygonOffsetFactor: -1,
        polygonOffsetUnits: -1,
      })
    );
    matMesh.position.set(0, 0.011, 0);
    matMesh.receiveShadow = true;
    scene.add(matMesh);

    const ringBorder = new THREE.Mesh(
      new THREE.RingGeometry(0.95, 0.985, 48),
      new THREE.MeshBasicMaterial({
        color: 0x9b111e,
        transparent: true,
        opacity: 0.45,
        side: THREE.DoubleSide,
        polygonOffset: true,
        polygonOffsetFactor: -2,
        polygonOffsetUnits: -2,
      })
    );
    ringBorder.rotation.x = -Math.PI / 2;
    ringBorder.position.y = 0.024;
    scene.add(ringBorder);

    // Contact shadow grounding plane
    const shadowCanvas = document.createElement('canvas');
    shadowCanvas.width = 128;
    shadowCanvas.height = 128;
    const sCtx = shadowCanvas.getContext('2d');
    if (sCtx) {
      const grad = sCtx.createRadialGradient(64, 64, 6, 64, 64, 60);
      grad.addColorStop(0, 'rgba(0,0,0,0.55)');
      grad.addColorStop(1, 'rgba(0,0,0,0)');
      sCtx.fillStyle = grad;
      sCtx.fillRect(0, 0, 128, 128);
    }
    const shadowTex = new THREE.CanvasTexture(shadowCanvas);
    shadowTex.colorSpace = THREE.SRGBColorSpace;
    const contactShadow = new THREE.Mesh(
      new THREE.PlaneGeometry(1.35, 1.35),
      new THREE.MeshBasicMaterial({
        map: shadowTex,
        transparent: true,
        depthWrite: false,
        opacity: 0.65,
      })
    );
    contactShadow.rotation.x = -Math.PI / 2;
    contactShadow.position.y = 0.026;
    scene.add(contactShadow);

    // Articulated Athlete Rig Materials
    const bodyMat = new THREE.MeshStandardMaterial({
      color: 0x262934,
      roughness: 0.62,
      metalness: 0.18,
    });
    const jointMat = new THREE.MeshStandardMaterial({
      color: 0xd6c7a1,
      roughness: 0.25,
      metalness: 0.82,
    });
    const accentMat = new THREE.MeshStandardMaterial({
      color: 0xe63946,
      emissive: 0x9b111e,
      emissiveIntensity: 0.65,
      roughness: 0.35,
      metalness: 0.3,
    });
    const metalMat = new THREE.MeshStandardMaterial({
      color: 0xc8ccd6,
      roughness: 0.2,
      metalness: 0.92,
    });
    const plateMat = new THREE.MeshStandardMaterial({
      color: 0x16181f,
      roughness: 0.55,
      metalness: 0.45,
    });

    const rig = createAthleteRig(bodyMat, jointMat, accentMat, metalMat, plateMat);
    scene.add(rig.root);

    if (!isSoftwareGl) {
      renderer.compile(scene, camera);
    }

    let frameId = 0;
    let disposed = false;
    let lastTime = performance.now();
    let cycleClock = 0;
    let lastPhaseKey = '';
    let completedCycles = 0;
    let lastAnimApplied: ExerciseAnimationType | null = null;

    const updateHighlights = (type: ExerciseAnimationType) => {
      const highlighted = getHighlightedGroups(type);
      for (const [key, meshes] of Object.entries(rig.partMeshes)) {
        const active = highlighted.has(key);
        for (const m of meshes) {
          const mat = m.material as THREE.MeshStandardMaterial;
          if (active) {
            mat.color.setHex(0xb82432);
            mat.emissive.setHex(0x8e121e);
            mat.emissiveIntensity = 0.5;
            mat.roughness = 0.42;
          } else {
            mat.color.setHex(0x262934);
            mat.emissive.setHex(0x000000);
            mat.emissiveIntensity = 0;
            mat.roughness = 0.65;
          }
        }
      }
      rig.bench.visible = type === 'lunge' && exercise.name.toLowerCase().includes('búlgar');
    };

    const afterDraw = (cb: () => void) => {
      const gl = renderer.getContext() as WebGL2RenderingContext;
      const sync = gl.fenceSync(gl.SYNC_GPU_COMMANDS_COMPLETE, 0);
      gl.flush();
      const poll = () => {
        if (disposed) return;
        const state = sync && gl.getSyncParameter(sync, gl.SYNC_STATUS);
        if (state === gl.UNSIGNALED) {
          frameId = window.setTimeout(poll, 5);
        } else {
          if (sync) gl.deleteSync(sync);
          frameId = window.setTimeout(cb, 80);
        }
      };
      frameId = window.setTimeout(poll, 5);
    };

    const tick = () => {
      if (disposed) return;
      const now = performance.now();
      const dt = Math.min(0.1, (now - lastTime) / 1000);
      lastTime = now;

      const currentType = animTypeRef.current;
      if (lastAnimApplied !== currentType) {
        updateHighlights(currentType);
        lastAnimApplied = currentType;
        cycleClock = 0;
        completedCycles = 0;
      }

      const showDb =
        hasDumbbellsRef.current &&
        currentType !== 'pushup' &&
        currentType !== 'plank' &&
        currentType !== 'mountainClimber' &&
        currentType !== 'gluteBridge';
      rig.dumbbellL.visible = showDb;
      rig.dumbbellR.visible = showDb;

      const { ecc, iso, con } = tempoRef.current;
      const totalCycle = ecc + iso + con;
      const speed = runningRef.current ? 1.0 : 0.72;
      cycleClock += dt * speed;

      if (cycleClock >= totalCycle) {
        cycleClock = cycleClock % totalCycle;
        if (runningRef.current && currentType !== 'plank') {
          completedCycles += 1;
          setTempoRepCount(completedCycles);
          playSoftPulse(true);
        }
      }

      let progress = 0;
      let phaseText = '';
      if (currentType === 'plank') {
        progress = 1;
        phaseText = runningRef.current ? 'Mantén tensión isométrica' : 'Vista previa · Isométrico';
      } else if (cycleClock < ecc) {
        progress = cycleClock / ecc;
        phaseText = `Fase excéntrica · Baja (${ecc} s)`;
      } else if (cycleClock < ecc + iso) {
        progress = 1;
        phaseText = `Pausa isométrica (${iso} s)`;
      } else {
        progress = 1 - (cycleClock - ecc - iso) / con;
        phaseText = `Fase concéntrica · Empuja (${con} s)`;
      }

      if (phaseText !== lastPhaseKey) {
        lastPhaseKey = phaseText;
        setPhaseLabel(phaseText);
        if (runningRef.current && currentType !== 'plank') {
          playSoftPulse(false);
        }
      }

      applyKinematics(rig, currentType, progress, now / 1000);

      // Smooth damped camera preset transitions
      const presetCfg = CAMERA_TARGETS[cameraPresetRef.current];
      _camTargetPos.set(presetCfg.pos[0], presetCfg.pos[1], presetCfg.pos[2]);
      _camLookAt.set(presetCfg.look[0], presetCfg.look[1], presetCfg.look[2]);
      camera.position.x = THREE.MathUtils.damp(camera.position.x, _camTargetPos.x, 6, dt);
      camera.position.y = THREE.MathUtils.damp(camera.position.y, _camTargetPos.y, 6, dt);
      camera.position.z = THREE.MathUtils.damp(camera.position.z, _camTargetPos.z, 6, dt);
      camera.lookAt(_camLookAt);

      renderer.render(scene, camera);

      if (isSoftwareGl) {
        afterDraw(tick);
      } else {
        frameId = requestAnimationFrame(tick);
      }
    };

    const handleResize = () => {
      if (!container || disposed) return;
      const w = Math.max(260, container.clientWidth || 520);
      const h = Math.max(240, container.clientHeight || 290);
      camera.aspect = w / h;
      camera.updateProjectionMatrix();
      renderer.setSize(w, h);
    };

    window.addEventListener('resize', handleResize);
    tick();

    return () => {
      disposed = true;
      window.removeEventListener('resize', handleResize);
      cancelAnimationFrame(frameId);
      clearTimeout(frameId);
      envRT.dispose();
      shadowTex.dispose();
      scene.traverse((obj) => {
        if (obj instanceof THREE.Mesh) {
          obj.geometry.dispose();
          if (Array.isArray(obj.material)) {
            obj.material.forEach((m) => m.dispose());
          } else {
            obj.material.dispose();
          }
        }
      });
      renderer.dispose();
    };
  }, []);

  const formattedSetTime = `${String(Math.floor(setElapsedSeconds / 60)).padStart(2, '0')}:${String(
    setElapsedSeconds % 60
  ).padStart(2, '0')}`;

  const timedRemaining = Math.max(0, targetRepsOrSeconds - setElapsedSeconds);

  return (
    <View style={styles.card}>
      {/* Top spec strip (clean static, no overlays obscuring center 3D athlete) */}
      <View style={styles.topStrip}>
        <View style={{ flex: 1 }}>
          <Text style={styles.topKicker}>GUÍA BIOMECÁNICA 3D · TEMPO {guide.tempoEccentricSeconds}-{guide.tempoIsometricSeconds}-{guide.tempoConcentricSeconds}</Text>
          <Text style={styles.phaseText}>{phaseLabel}</Text>
        </View>
        <View style={styles.timerReadoutBox}>
          <Text style={styles.timerReadoutLabel}>
            {isTimed ? 'OBJETIVO' : 'TIEMPO DE SERIE'}
          </Text>
          <Text style={styles.timerReadoutVal}>
            {isTimed
              ? `${String(timedRemaining).padStart(2, '0')} s`
              : formattedSetTime}
          </Text>
        </View>
      </View>

      {/* Isolated WebGL 3D Canvas Viewport (100% unobstructed center) */}
      <View style={styles.canvasWrapper}>
        {Platform.OS === 'web' ? (
          <div
            ref={mountRef}
            style={{ width: '100%', height: 280, backgroundColor: '#0B0B0E' }}
          />
        ) : (
          <View style={styles.nativePlaceholder}>
            <Text style={styles.phaseText}>Vista 3D disponible en WebGL / Expo GL</Text>
          </View>
        )}
      </View>

      {/* Compact Unified Bottom Control Bar (no backdrop-filter over WebGL) */}
      <View style={styles.bottomDock}>
        <View style={styles.timerControlsRow}>
          <Pressable
            onPress={onToggleSetTimer}
            accessibilityRole="button"
            style={({ pressed }) => [
              styles.playSetBtn,
              isSetTimerRunning && styles.playSetBtnActive,
              pressed && { opacity: 0.85 },
            ]}
          >
            {isSetTimerRunning ? (
              <Pause size={15} color={Palette.paper} />
            ) : (
              <Play size={15} color={Palette.paper} fill={Palette.paper} />
            )}
            <Text style={styles.playSetBtnText}>
              {isSetTimerRunning
                ? isTimed
                  ? 'Pausar cuenta'
                  : `Pausar · Rep ${Math.min(tempoRepCount, targetRepsOrSeconds)}/${targetRepsOrSeconds}`
                : isTimed
                  ? `Cronometrar ${targetRepsOrSeconds} s`
                  : 'Cronometrar serie'}
            </Text>
          </Pressable>

          <Pressable
            onPress={onResetSetTimer}
            accessibilityRole="button"
            style={styles.iconBtn}
          >
            <RotateCcw size={15} color={Palette.textSecondary} />
          </Pressable>

          <Pressable
            onPress={() => setSoundEnabled((s) => !s)}
            accessibilityRole="button"
            style={styles.iconBtn}
          >
            {soundEnabled && !isSilentMode ? (
              <Volume2 size={15} color={Palette.champagne} />
            ) : (
              <VolumeX size={15} color={Palette.textTertiary} />
            )}
          </Pressable>
        </View>

        <View style={styles.cameraRow}>
          <View style={styles.cameraLabelRow}>
            <Eye size={13} color={Palette.textTertiary} />
            <Text style={styles.cameraLabel}>Ángulo</Text>
          </View>
          <View style={styles.cameraPills}>
            {(
              [
                { id: 'threeQuarter', label: '3/4' },
                { id: 'side', label: 'Perfil' },
                { id: 'front', label: 'Frontal' },
              ] as { id: CameraPreset; label: string }[]
            ).map((p) => (
              <Pressable
                key={p.id}
                onPress={() => setCameraPreset(p.id)}
                style={[
                  styles.cameraPill,
                  cameraPreset === p.id && styles.cameraPillActive,
                ]}
              >
                <Text
                  style={[
                    styles.cameraPillText,
                    cameraPreset === p.id && { color: Palette.paper },
                  ]}
                >
                  {p.label}
                </Text>
              </Pressable>
            ))}
          </View>
        </View>
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  card: {
    backgroundColor: Palette.matte,
    borderRadius: Radii.xl,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    overflow: 'hidden',
  },
  topStrip: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 12,
    paddingHorizontal: 16,
    paddingVertical: 12,
    borderBottomWidth: 1,
    borderBottomColor: Palette.borderSubtle,
    backgroundColor: Palette.surfaceElevated,
  },
  topKicker: {
    color: Palette.redText,
    fontSize: 10,
    fontWeight: '700',
    letterSpacing: 1.2,
    fontFamily: Fonts.sans,
  },
  phaseText: {
    color: Palette.paper,
    fontSize: 13,
    fontWeight: '600',
    marginTop: 2,
    fontFamily: Fonts.sans,
  },
  timerReadoutBox: {
    alignItems: 'flex-end',
    backgroundColor: Palette.matte,
    borderRadius: Radii.sm,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    paddingHorizontal: 10,
    paddingVertical: 6,
  },
  timerReadoutLabel: {
    color: Palette.textTertiary,
    fontSize: 9,
    fontWeight: '700',
    letterSpacing: 1,
  },
  timerReadoutVal: {
    color: Palette.champagne,
    fontSize: 18,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
    fontFamily: Fonts.sans,
  },
  canvasWrapper: {
    width: '100%',
    height: 280,
    backgroundColor: '#0B0B0E',
  },
  nativePlaceholder: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
  },
  bottomDock: {
    paddingHorizontal: 14,
    paddingVertical: 12,
    borderTopWidth: 1,
    borderTopColor: Palette.borderSubtle,
    backgroundColor: Palette.surfaceElevated,
    gap: 10,
  },
  timerControlsRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  playSetBtn: {
    flex: 1,
    minHeight: 44,
    borderRadius: Radii.md,
    backgroundColor: Palette.burgundy,
    borderWidth: 1,
    borderColor: Palette.redBorderTint,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    paddingHorizontal: 14,
  },
  playSetBtnActive: {
    backgroundColor: Palette.red,
  },
  playSetBtnText: {
    color: Palette.paper,
    fontSize: 13,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
    fontFamily: Fonts.sans,
  },
  iconBtn: {
    width: 44,
    height: 44,
    borderRadius: Radii.md,
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    alignItems: 'center',
    justifyContent: 'center',
  },
  cameraRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 8,
  },
  cameraLabelRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 5,
  },
  cameraLabel: {
    color: Palette.textTertiary,
    fontSize: 12,
    fontWeight: '600',
  },
  cameraPills: {
    flexDirection: 'row',
    gap: 6,
  },
  cameraPill: {
    minHeight: 34,
    paddingHorizontal: 12,
    borderRadius: Radii.sm,
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    alignItems: 'center',
    justifyContent: 'center',
  },
  cameraPillActive: {
    backgroundColor: Palette.burgundy,
    borderColor: Palette.red,
  },
  cameraPillText: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
  },
});
