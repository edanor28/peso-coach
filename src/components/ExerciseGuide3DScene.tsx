import React, { useEffect, useMemo, useRef, useState } from 'react';
import { View, Text, Pressable, StyleSheet, Platform } from 'react-native';
import * as THREE from 'three';
import { Canvas, useFrame, useThree } from '@react-three/fiber';
import { OrbitControls } from '@react-three/drei';
import type { OrbitControls as OrbitControlsImpl } from 'three-stdlib';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
import { Play, Pause, RotateCcw, Eye, Gauge } from 'lucide-react';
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
type PlaybackSpeed = 0.5 | 1 | 1.5;

interface ExerciseGuide3DSceneProps {
  exercise: Exercise;
}

const CAMERA_PRESETS: Record<
  CameraPreset,
  { pos: [number, number, number]; target: [number, number, number]; label: string }
> = {
  threeQuarter: { pos: [2.25, 1.55, 2.55], target: [0, 0.88, 0], label: '3/4' },
  side: { pos: [3.1, 1.25, 0.15], target: [0, 0.84, 0], label: 'Perfil' },
  front: { pos: [0.08, 1.48, 3.05], target: [0, 0.9, 0], label: 'Frontal' },
};

// Module-scope reusable vectors & colors (zero GC inside useFrame)
const _targetCamPos = new THREE.Vector3();
const _targetLook = new THREE.Vector3();
const _activeEmissive = new THREE.Color('#E63946');
const _idleEmissive = new THREE.Color('#000000');

// Software WebGL probe (runs once lazily on web)
let cachedIsSoftwareGl: boolean | null = null;
function detectSoftwareGl(): boolean {
  if (cachedIsSoftwareGl !== null) return cachedIsSoftwareGl;
  if (typeof document === 'undefined') {
    cachedIsSoftwareGl = true;
    return true;
  }
  try {
    const canvas = document.createElement('canvas');
    const gl = canvas.getContext('webgl2');
    if (!gl) {
      cachedIsSoftwareGl = true;
      return true;
    }
    const ext = gl.getExtension('WEBGL_debug_renderer_info');
    const param = ext ? ext.UNMASKED_RENDERER_WEBGL : gl.RENDERER;
    const gpu = String(gl.getParameter(param) ?? '');
    gl.getExtension('WEBGL_lose_context')?.loseContext();
    cachedIsSoftwareGl = /SwiftShader|llvmpipe|softpipe|Software|Basic Render/i.test(gpu);
    return cachedIsSoftwareGl;
  } catch {
    cachedIsSoftwareGl = true;
    return true;
  }
}

function detectExerciseAnimation(exercise: Exercise): ExerciseAnimationType {
  const text = `${exercise.id} ${exercise.catalogId ?? ''} ${exercise.name}`.toLowerCase();
  if (text.includes('mountain') || text.includes('escalador') || text.includes('climber')) {
    return 'mountainClimber';
  }
  if (text.includes('puente') || text.includes('bridge') || text.includes('hip thrust')) {
    return 'gluteBridge';
  }
  if (
    text.includes('plancha') ||
    text.includes('plank') ||
    text.includes('dead bug') ||
    (text.includes('isométric') && exercise.metricUnit === 'seconds')
  ) {
    return 'plank';
  }
  if (text.includes('talon') || text.includes('gemelo') || text.includes('calf')) {
    return 'calfRaise';
  }
  if (
    text.includes('búlgar') ||
    text.includes('bulgar') ||
    text.includes('zancada') ||
    text.includes('lunge') ||
    text.includes('step_up')
  ) {
    return 'lunge';
  }
  if (
    text.includes('peso muerto') ||
    text.includes('deadlift') ||
    text.includes('rumano') ||
    text.includes('hinge') ||
    text.includes('buenos días') ||
    text.includes('superman')
  ) {
    return 'rdl';
  }
  if (
    text.includes('flexion') ||
    text.includes('push') ||
    text.includes('fondos') ||
    text.includes('dip')
  ) {
    return 'pushup';
  }
  if (text.includes('militar') || text.includes('press') || text.includes('hombro')) {
    return 'press';
  }
  if (
    text.includes('remo') ||
    text.includes('row') ||
    text.includes('espalda') ||
    text.includes('escapul') ||
    text.includes('pull')
  ) {
    return 'row';
  }
  if (text.includes('lateral') || text.includes('pájaro') || text.includes('vuelo')) {
    return 'lateralRaise';
  }
  if (text.includes('curl') || text.includes('bíceps') || text.includes('biceps')) {
    return 'curl';
  }
  if (text.includes('sentadilla') || text.includes('squat') || text.includes('goblet')) {
    return 'squat';
  }
  if (exercise.metricUnit === 'seconds') return 'plank';
  return 'squat';
}

function getHighlightedMuscleGroups(animType: ExerciseAnimationType): Set<string> {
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

// Procedural contact shadow texture (zero external image files)
function createContactShadowTexture(): THREE.CanvasTexture | null {
  if (typeof document === 'undefined') return null;
  const size = 256;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d');
  if (!ctx) return null;
  const grad = ctx.createRadialGradient(size / 2, size / 2, 12, size / 2, size / 2, size / 2);
  grad.addColorStop(0, 'rgba(0,0,0,0.68)');
  grad.addColorStop(0.55, 'rgba(0,0,0,0.28)');
  grad.addColorStop(1, 'rgba(0,0,0,0)');
  ctx.fillStyle = grad;
  ctx.fillRect(0, 0, size, size);
  const tex = new THREE.CanvasTexture(canvas);
  tex.colorSpace = THREE.SRGBColorSpace;
  return tex;
}

// ============================================================================
// R3F Child: Studio RoomEnvironment PMREM (mandatory for PBR reflections)
// ============================================================================
const StudioEnvironment: React.FC = () => {
  const { gl, scene } = useThree();

  useEffect(() => {
    const pmrem = new THREE.PMREMGenerator(gl);
    const roomEnv = new RoomEnvironment();
    const envTarget = pmrem.fromScene(roomEnv, 0.04);
    scene.environment = envTarget.texture;
    roomEnv.dispose();
    pmrem.dispose();

    return () => {
      scene.environment = null;
      envTarget.dispose();
    };
  }, [gl, scene]);

  return null;
};

// ============================================================================
// R3F Child: Software WebGL FenceSync Pacer (never starves CPU)
// ============================================================================
const SoftwareGlPacer: React.FC<{ enabled: boolean; isPlaying: boolean }> = ({
  enabled,
  isPlaying,
}) => {
  const { gl, invalidate } = useThree();

  useEffect(() => {
    if (!enabled) return;
    let timerId = 0;
    let disposed = false;

    const scheduleNext = () => {
      if (disposed || !isPlaying) return;
      const ctx = gl.getContext() as WebGL2RenderingContext;
      const sync = typeof ctx.fenceSync === 'function'
        ? ctx.fenceSync(ctx.SYNC_GPU_COMMANDS_COMPLETE, 0)
        : null;
      if (sync) ctx.flush();

      const poll = () => {
        if (disposed || !isPlaying) {
          if (sync) ctx.deleteSync(sync);
          return;
        }
        const state = sync ? ctx.getSyncParameter(sync, ctx.SYNC_STATUS) : ctx.SIGNALED;
        if (state === ctx.UNSIGNALED) {
          timerId = window.setTimeout(poll, 8);
        } else {
          if (sync) ctx.deleteSync(sync);
          timerId = window.setTimeout(() => {
            if (!disposed && isPlaying) {
              invalidate();
              scheduleNext();
            }
          }, 80);
        }
      };

      timerId = window.setTimeout(poll, 8);
    };

    invalidate();
    if (isPlaying) {
      scheduleNext();
    }

    return () => {
      disposed = true;
      window.clearTimeout(timerId);
    };
  }, [enabled, isPlaying, gl, invalidate]);

  return null;
};

// ============================================================================
// R3F Child: Camera Rig with smooth damping that yields to user OrbitControls
// ============================================================================
const CameraRig: React.FC<{
  preset: CameraPreset;
  presetVersion: number;
  isSoftwareGl: boolean;
}> = ({ preset, presetVersion, isSoftwareGl }) => {
  const controlsRef = useRef<OrbitControlsImpl | null>(null);
  const { camera, invalidate } = useThree();
  const isTransitioningRef = useRef(true);

  useEffect(() => {
    isTransitioningRef.current = true;
    invalidate();
  }, [preset, presetVersion, invalidate]);

  useFrame((_, delta) => {
    const dt = Math.min(delta, 0.1);
    if (!isTransitioningRef.current) return;

    const cfg = CAMERA_PRESETS[preset];
    _targetCamPos.set(cfg.pos[0], cfg.pos[1], cfg.pos[2]);
    _targetLook.set(cfg.target[0], cfg.target[1], cfg.target[2]);

    camera.position.x = THREE.MathUtils.damp(camera.position.x, _targetCamPos.x, 6.5, dt);
    camera.position.y = THREE.MathUtils.damp(camera.position.y, _targetCamPos.y, 6.5, dt);
    camera.position.z = THREE.MathUtils.damp(camera.position.z, _targetCamPos.z, 6.5, dt);

    if (controlsRef.current) {
      controlsRef.current.target.x = THREE.MathUtils.damp(
        controlsRef.current.target.x,
        _targetLook.x,
        6.5,
        dt
      );
      controlsRef.current.target.y = THREE.MathUtils.damp(
        controlsRef.current.target.y,
        _targetLook.y,
        6.5,
        dt
      );
      controlsRef.current.target.z = THREE.MathUtils.damp(
        controlsRef.current.target.z,
        _targetLook.z,
        6.5,
        dt
      );
      controlsRef.current.update();
    } else {
      camera.lookAt(_targetLook);
    }

    if (camera.position.distanceToSquared(_targetCamPos) < 0.0008) {
      isTransitioningRef.current = false;
    }
  });

  return (
    <OrbitControls
      ref={controlsRef}
      makeDefault
      enablePan={false}
      enableDamping={!isSoftwareGl}
      dampingFactor={0.07}
      minDistance={1.9}
      maxDistance={5.0}
      minPolarAngle={0.3}
      maxPolarAngle={Math.PI / 2 - 0.04}
      target={CAMERA_PRESETS.threeQuarter.target}
      onStart={() => {
        isTransitioningRef.current = false;
      }}
      onChange={() => {
        if (isSoftwareGl) invalidate();
      }}
    />
  );
};

// ============================================================================
// R3F Child: Articulated Biomechanical Athlete Model
// ============================================================================
interface DumbbellMeshProps {
  visible: boolean;
  metalMat: THREE.MeshStandardMaterial;
  plateMat: THREE.MeshStandardMaterial;
}

const DumbbellProp: React.FC<DumbbellMeshProps> = ({ visible, metalMat, plateMat }) => {
  if (!visible) return null;
  return (
    <group position={[0, -0.29, 0.02]}>
      <mesh rotation={[0, 0, Math.PI / 2]} material={metalMat}>
        <cylinderGeometry args={[0.018, 0.018, 0.24, 12]} />
      </mesh>
      <mesh position={[-0.105, 0, 0]} rotation={[0, 0, Math.PI / 2]} material={plateMat} castShadow>
        <cylinderGeometry args={[0.068, 0.068, 0.055, 6]} />
      </mesh>
      <mesh position={[0.105, 0, 0]} rotation={[0, 0, Math.PI / 2]} material={plateMat} castShadow>
        <cylinderGeometry args={[0.068, 0.068, 0.055, 6]} />
      </mesh>
    </group>
  );
};

interface AthleteModelProps {
  animType: ExerciseAnimationType;
  hasDumbbells: boolean;
  showBench: boolean;
  eccentricSeconds: number;
  isometricSeconds: number;
  concentricSeconds: number;
  isPlaying: boolean;
  speed: PlaybackSpeed;
  onPhaseChange: (label: string) => void;
}

const BiomechanicalAthlete: React.FC<AthleteModelProps> = ({
  animType,
  hasDumbbells,
  showBench,
  eccentricSeconds,
  isometricSeconds,
  concentricSeconds,
  isPlaying,
  speed,
  onPhaseChange,
}) => {
  const pelvisRef = useRef<THREE.Group>(null);
  const torsoRef = useRef<THREE.Group>(null);
  const headRef = useRef<THREE.Group>(null);
  const shoulderLRef = useRef<THREE.Group>(null);
  const shoulderRRef = useRef<THREE.Group>(null);
  const elbowLRef = useRef<THREE.Group>(null);
  const elbowRRef = useRef<THREE.Group>(null);
  const hipLRef = useRef<THREE.Group>(null);
  const hipRRef = useRef<THREE.Group>(null);
  const kneeLRef = useRef<THREE.Group>(null);
  const kneeRRef = useRef<THREE.Group>(null);

  const cycleTimeRef = useRef(0);
  const totalTimeRef = useRef(0);
  const lastPhaseLabelRef = useRef('');

  const highlightedGroups = useMemo(() => getHighlightedMuscleGroups(animType), [animType]);

  // Distinct PBR materials with >= 0.25 roughness contrast between adjacent surfaces
  const materials = useMemo(() => {
    const createBodyMat = () =>
      new THREE.MeshStandardMaterial({
        color: '#2B2B33',
        roughness: 0.42,
        metalness: 0.22,
      });

    const parts: Record<string, THREE.MeshStandardMaterial> = {
      pelvis: createBodyMat(),
      torso: createBodyMat(),
      chest: createBodyMat(),
      shoulderL: createBodyMat(),
      shoulderR: createBodyMat(),
      upperArmL: createBodyMat(),
      upperArmR: createBodyMat(),
      forearmL: createBodyMat(),
      forearmR: createBodyMat(),
      thighL: createBodyMat(),
      thighR: createBodyMat(),
      calfL: createBodyMat(),
      calfR: createBodyMat(),
    };

    const joint = new THREE.MeshStandardMaterial({
      color: '#17171C',
      roughness: 0.72,
      metalness: 0.12,
    });

    const accent = new THREE.MeshStandardMaterial({
      color: '#E63946',
      emissive: '#9B111E',
      emissiveIntensity: 0.55,
      roughness: 0.28,
      metalness: 0.35,
    });

    const metal = new THREE.MeshStandardMaterial({
      color: '#E5C07B',
      roughness: 0.18,
      metalness: 0.92,
    });

    const plate = new THREE.MeshStandardMaterial({
      color: '#1E1E24',
      roughness: 0.65,
      metalness: 0.28,
    });

    const cranium = createBodyMat();

    return { parts, joint, accent, metal, plate, cranium };
  }, []);

  useEffect(() => {
    return () => {
      Object.values(materials.parts).forEach((m) => m.dispose());
      materials.joint.dispose();
      materials.accent.dispose();
      materials.metal.dispose();
      materials.plate.dispose();
      materials.cranium.dispose();
    };
  }, [materials]);

  // Reset cycle cleanly when exercise changes
  useEffect(() => {
    cycleTimeRef.current = 0;
    lastPhaseLabelRef.current = '';
  }, [animType]);

  useFrame((_, delta) => {
    const dt = Math.min(delta, 0.08);
    if (isPlaying) {
      cycleTimeRef.current += dt * speed;
      totalTimeRef.current += dt * speed;
    }

    const ecc = Math.max(1, eccentricSeconds);
    const iso = Math.max(0.5, isometricSeconds);
    const con = Math.max(1, concentricSeconds);
    const topPause = 0.45;
    const cycleDur = ecc + iso + con + topPause;
    const t = cycleTimeRef.current % cycleDur;

    let p = 0;
    let phaseLabel = '';

    if (animType === 'plank') {
      p = 1;
      phaseLabel = 'Tensión isométrica continua';
    } else if (animType === 'mountainClimber') {
      p = 0.5 + 0.5 * Math.sin(totalTimeRef.current * 5.2);
      phaseLabel = 'Cadencia alterna controlada';
    } else if (t < ecc) {
      p = t / ecc;
      phaseLabel = `Fase excéntrica · ${ecc}s`;
    } else if (t < ecc + iso) {
      p = 1;
      phaseLabel = `Pausa isométrica · ${iso}s`;
    } else if (t < ecc + iso + con) {
      p = 1 - (t - ecc - iso) / con;
      phaseLabel = `Fase concéntrica · ${con}s`;
    } else {
      p = 0;
      phaseLabel = 'Posición inicial · Control';
    }

    if (phaseLabel !== lastPhaseLabelRef.current) {
      lastPhaseLabelRef.current = phaseLabel;
      onPhaseChange(phaseLabel);
    }

    const pelvis = pelvisRef.current;
    const torso = torsoRef.current;
    const head = headRef.current;
    const shoulderL = shoulderLRef.current;
    const shoulderR = shoulderRRef.current;
    const elbowL = elbowLRef.current;
    const elbowR = elbowRRef.current;
    const hipL = hipLRef.current;
    const hipR = hipRRef.current;
    const kneeL = kneeLRef.current;
    const kneeR = kneeRRef.current;

    if (
      !pelvis ||
      !torso ||
      !head ||
      !shoulderL ||
      !shoulderR ||
      !elbowL ||
      !elbowR ||
      !hipL ||
      !hipR ||
      !kneeL ||
      !kneeR
    ) {
      return;
    }

    // Reset neutral anatomical pose
    pelvis.position.set(0, 0.94, 0);
    pelvis.rotation.set(0, 0, 0);
    torso.rotation.set(0, 0, 0);
    head.rotation.set(0, 0, 0);
    shoulderL.rotation.set(0, 0, 0.08);
    shoulderR.rotation.set(0, 0, -0.08);
    elbowL.rotation.set(0, 0, 0);
    elbowR.rotation.set(0, 0, 0);
    hipL.rotation.set(0, 0, 0);
    hipR.rotation.set(0, 0, 0);
    kneeL.rotation.set(0, 0, 0);
    kneeR.rotation.set(0, 0, 0);

    const s = THREE.MathUtils.smoothstep(p, 0, 1);
    const timeSec = totalTimeRef.current;

    switch (animType) {
      case 'squat': {
        pelvis.position.y = THREE.MathUtils.lerp(0.94, 0.56, s);
        pelvis.position.z = THREE.MathUtils.lerp(0, -0.14, s);
        torso.rotation.x = THREE.MathUtils.lerp(0.06, 0.38, s);
        hipL.rotation.x = THREE.MathUtils.lerp(-0.04, -1.35, s);
        hipR.rotation.x = THREE.MathUtils.lerp(-0.04, -1.35, s);
        hipL.rotation.z = -0.12;
        hipR.rotation.z = 0.12;
        kneeL.rotation.x = THREE.MathUtils.lerp(0.08, 1.55, s);
        kneeR.rotation.x = THREE.MathUtils.lerp(0.08, 1.55, s);
        shoulderL.rotation.x = THREE.MathUtils.lerp(-0.3, -1.15, s);
        shoulderR.rotation.x = THREE.MathUtils.lerp(-0.3, -1.15, s);
        elbowL.rotation.x = THREE.MathUtils.lerp(-0.6, -0.85, s);
        elbowR.rotation.x = THREE.MathUtils.lerp(-0.6, -0.85, s);
        break;
      }
      case 'lunge': {
        pelvis.position.y = THREE.MathUtils.lerp(0.92, 0.58, s);
        torso.rotation.x = THREE.MathUtils.lerp(0.08, 0.22, s);
        hipL.rotation.x = THREE.MathUtils.lerp(-0.35, -1.25, s);
        kneeL.rotation.x = THREE.MathUtils.lerp(0.45, 1.4, s);
        hipR.rotation.x = THREE.MathUtils.lerp(0.45, 0.65, s);
        kneeR.rotation.x = THREE.MathUtils.lerp(0.4, 1.35, s);
        shoulderL.rotation.z = 0.15;
        shoulderR.rotation.z = -0.15;
        break;
      }
      case 'rdl': {
        pelvis.position.y = THREE.MathUtils.lerp(0.94, 0.84, s);
        pelvis.position.z = THREE.MathUtils.lerp(0, -0.22, s);
        torso.rotation.x = THREE.MathUtils.lerp(0.05, 1.18, s);
        head.rotation.x = THREE.MathUtils.lerp(0, -0.45, s);
        hipL.rotation.x = THREE.MathUtils.lerp(-0.04, -0.28, s);
        hipR.rotation.x = THREE.MathUtils.lerp(-0.04, -0.28, s);
        kneeL.rotation.x = THREE.MathUtils.lerp(0.1, 0.35, s);
        kneeR.rotation.x = THREE.MathUtils.lerp(0.1, 0.35, s);
        shoulderL.rotation.x = THREE.MathUtils.lerp(-0.08, -1.12, s);
        shoulderR.rotation.x = THREE.MathUtils.lerp(-0.08, -1.12, s);
        break;
      }
      case 'pushup': {
        pelvis.position.set(0, THREE.MathUtils.lerp(0.48, 0.24, s), -0.15);
        pelvis.rotation.x = THREE.MathUtils.lerp(1.24, 1.48, s);
        torso.rotation.x = 0.05;
        head.rotation.x = -0.65;
        shoulderL.rotation.x = THREE.MathUtils.lerp(-1.35, -0.65, s);
        shoulderR.rotation.x = THREE.MathUtils.lerp(-1.35, -0.65, s);
        shoulderL.rotation.z = THREE.MathUtils.lerp(0.18, 0.65, s);
        shoulderR.rotation.z = THREE.MathUtils.lerp(-0.18, -0.65, s);
        elbowL.rotation.x = THREE.MathUtils.lerp(-0.15, -1.45, s);
        elbowR.rotation.x = THREE.MathUtils.lerp(-0.15, -1.45, s);
        break;
      }
      case 'press': {
        torso.rotation.x = -0.04;
        shoulderL.rotation.x = THREE.MathUtils.lerp(-1.25, -2.95, s);
        shoulderR.rotation.x = THREE.MathUtils.lerp(-1.25, -2.95, s);
        shoulderL.rotation.z = THREE.MathUtils.lerp(0.42, 0.14, s);
        shoulderR.rotation.z = THREE.MathUtils.lerp(-0.42, -0.14, s);
        elbowL.rotation.x = THREE.MathUtils.lerp(-1.55, -0.12, s);
        elbowR.rotation.x = THREE.MathUtils.lerp(-1.55, -0.12, s);
        break;
      }
      case 'row': {
        pelvis.position.y = 0.86;
        torso.rotation.x = 0.85;
        head.rotation.x = -0.35;
        hipL.rotation.x = -0.22;
        hipR.rotation.x = -0.22;
        kneeL.rotation.x = 0.35;
        kneeR.rotation.x = 0.35;
        shoulderL.rotation.x = THREE.MathUtils.lerp(-0.85, 0.45, s);
        shoulderR.rotation.x = THREE.MathUtils.lerp(-0.85, 0.45, s);
        elbowL.rotation.x = THREE.MathUtils.lerp(-0.15, -1.35, s);
        elbowR.rotation.x = THREE.MathUtils.lerp(-0.15, -1.35, s);
        break;
      }
      case 'lateralRaise': {
        shoulderL.rotation.z = THREE.MathUtils.lerp(0.12, 1.42, s);
        shoulderR.rotation.z = THREE.MathUtils.lerp(-0.12, -1.42, s);
        elbowL.rotation.x = -0.22;
        elbowR.rotation.x = -0.22;
        break;
      }
      case 'curl': {
        shoulderL.rotation.x = -0.08;
        shoulderR.rotation.x = -0.08;
        elbowL.rotation.x = THREE.MathUtils.lerp(-0.18, -2.1, s);
        elbowR.rotation.x = THREE.MathUtils.lerp(-0.18, -2.1, s);
        break;
      }
      case 'plank': {
        const breathe = Math.sin(timeSec * 2.4) * 0.014;
        pelvis.position.set(0, 0.34 + breathe, -0.18);
        pelvis.rotation.x = 1.46;
        head.rotation.x = -0.5;
        shoulderL.rotation.x = -1.45;
        shoulderR.rotation.x = -1.45;
        elbowL.rotation.x = -1.35;
        elbowR.rotation.x = -1.35;
        break;
      }
      case 'mountainClimber': {
        const alt = Math.sin(timeSec * 5.2);
        pelvis.position.set(0, 0.44, -0.14);
        pelvis.rotation.x = 1.28;
        head.rotation.x = -0.55;
        shoulderL.rotation.x = -1.35;
        shoulderR.rotation.x = -1.35;
        hipL.rotation.x = THREE.MathUtils.clamp(-alt * 1.1, -1.2, 0.15);
        kneeL.rotation.x = THREE.MathUtils.clamp(alt * 1.4, 0.1, 1.5);
        hipR.rotation.x = THREE.MathUtils.clamp(alt * 1.1, -1.2, 0.15);
        kneeR.rotation.x = THREE.MathUtils.clamp(-alt * 1.4, 0.1, 1.5);
        break;
      }
      case 'gluteBridge': {
        pelvis.position.set(0, THREE.MathUtils.lerp(0.14, 0.42, s), -0.1);
        pelvis.rotation.x = THREE.MathUtils.lerp(-1.55, -1.15, s);
        torso.rotation.x = THREE.MathUtils.lerp(0, -0.35, s);
        hipL.rotation.x = THREE.MathUtils.lerp(-1.15, -0.45, s);
        hipR.rotation.x = THREE.MathUtils.lerp(-1.15, -0.45, s);
        kneeL.rotation.x = THREE.MathUtils.lerp(1.95, 1.45, s);
        kneeR.rotation.x = THREE.MathUtils.lerp(1.95, 1.45, s);
        break;
      }
      case 'calfRaise': {
        pelvis.position.y = THREE.MathUtils.lerp(0.94, 1.07, s);
        shoulderL.rotation.z = 0.12;
        shoulderR.rotation.z = -0.12;
        break;
      }
    }

    // Dynamic muscle recruitment intensity tied smoothly to contraction progress
    const emissiveGain = 0.25 + 0.58 * s;
    for (const [key, mat] of Object.entries(materials.parts)) {
      if (highlightedGroups.has(key)) {
        mat.emissive.copy(_activeEmissive);
        mat.emissiveIntensity = emissiveGain;
      } else {
        mat.emissive.copy(_idleEmissive);
        mat.emissiveIntensity = 0;
      }
    }
  });

  return (
    <group>
      {/* Articulated Pelvis Root */}
      <group ref={pelvisRef} position={[0, 0.94, 0]}>
        <mesh material={materials.parts.pelvis} castShadow receiveShadow>
          <boxGeometry args={[0.32, 0.15, 0.19]} />
        </mesh>

        {/* Torso & Chest */}
        <group ref={torsoRef} position={[0, 0.08, 0]}>
          <mesh position={[0, 0.13, 0]} material={materials.parts.torso} castShadow receiveShadow>
            <cylinderGeometry args={[0.145, 0.125, 0.24, 14]} />
          </mesh>
          <mesh position={[0, 0.34, 0.01]} material={materials.parts.chest} castShadow receiveShadow>
            <boxGeometry args={[0.38, 0.24, 0.21]} />
          </mesh>
          {/* Spine Biomechanical Alignment Guide */}
          <mesh position={[0, 0.26, -0.1]} material={materials.accent}>
            <boxGeometry args={[0.048, 0.32, 0.036]} />
          </mesh>

          {/* Neck & Head */}
          <group ref={headRef} position={[0, 0.49, 0]}>
            <mesh position={[0, 0.04, 0]} material={materials.joint}>
              <cylinderGeometry args={[0.05, 0.058, 0.09, 12]} />
            </mesh>
            <mesh position={[0, 0.17, 0]} scale={[0.92, 1.08, 0.98]} material={materials.cranium} castShadow>
              <sphereGeometry args={[0.115, 18, 16]} />
            </mesh>
            <mesh position={[0, 0.18, 0.095]} material={materials.accent}>
              <boxGeometry args={[0.16, 0.04, 0.038]} />
            </mesh>
          </group>

          {/* Left Arm */}
          <group ref={shoulderLRef} position={[-0.24, 0.41, 0]}>
            <mesh material={materials.parts.shoulderL} castShadow>
              <sphereGeometry args={[0.068, 14, 14]} />
            </mesh>
            <mesh position={[0, -0.15, 0]} material={materials.parts.upperArmL} castShadow>
              <capsuleGeometry args={[0.048, 0.22, 8, 12]} />
            </mesh>
            <group ref={elbowLRef} position={[0, -0.3, 0]}>
              <mesh material={materials.joint}>
                <sphereGeometry args={[0.044, 12, 12]} />
              </mesh>
              <mesh position={[0, -0.14, 0]} material={materials.parts.forearmL} castShadow>
                <capsuleGeometry args={[0.04, 0.2, 8, 12]} />
              </mesh>
              <mesh position={[0, -0.28, 0]} material={materials.joint}>
                <sphereGeometry args={[0.042, 10, 10]} />
              </mesh>
              <DumbbellProp
                visible={hasDumbbells}
                metalMat={materials.metal}
                plateMat={materials.plate}
              />
            </group>
          </group>

          {/* Right Arm */}
          <group ref={shoulderRRef} position={[0.24, 0.41, 0]}>
            <mesh material={materials.parts.shoulderR} castShadow>
              <sphereGeometry args={[0.068, 14, 14]} />
            </mesh>
            <mesh position={[0, -0.15, 0]} material={materials.parts.upperArmR} castShadow>
              <capsuleGeometry args={[0.048, 0.22, 8, 12]} />
            </mesh>
            <group ref={elbowRRef} position={[0, -0.3, 0]}>
              <mesh material={materials.joint}>
                <sphereGeometry args={[0.044, 12, 12]} />
              </mesh>
              <mesh position={[0, -0.14, 0]} material={materials.parts.forearmR} castShadow>
                <capsuleGeometry args={[0.04, 0.2, 8, 12]} />
              </mesh>
              <mesh position={[0, -0.28, 0]} material={materials.joint}>
                <sphereGeometry args={[0.042, 10, 10]} />
              </mesh>
              <DumbbellProp
                visible={hasDumbbells}
                metalMat={materials.metal}
                plateMat={materials.plate}
              />
            </group>
          </group>
        </group>

        {/* Left Leg */}
        <group ref={hipLRef} position={[-0.11, -0.05, 0]}>
          <mesh material={materials.joint}>
            <sphereGeometry args={[0.062, 12, 12]} />
          </mesh>
          <mesh position={[0, -0.22, 0]} material={materials.parts.thighL} castShadow>
            <capsuleGeometry args={[0.066, 0.31, 8, 12]} />
          </mesh>
          <group ref={kneeLRef} position={[0, -0.43, 0]}>
            <mesh material={materials.joint}>
              <sphereGeometry args={[0.052, 12, 12]} />
            </mesh>
            <mesh position={[0, -0.21, 0]} material={materials.parts.calfL} castShadow>
              <capsuleGeometry args={[0.05, 0.3, 8, 12]} />
            </mesh>
            <mesh position={[0, -0.42, 0.05]} material={materials.joint} castShadow>
              <boxGeometry args={[0.11, 0.07, 0.22]} />
            </mesh>
          </group>
        </group>

        {/* Right Leg */}
        <group ref={hipRRef} position={[0.11, -0.05, 0]}>
          <mesh material={materials.joint}>
            <sphereGeometry args={[0.062, 12, 12]} />
          </mesh>
          <mesh position={[0, -0.22, 0]} material={materials.parts.thighR} castShadow>
            <capsuleGeometry args={[0.066, 0.31, 8, 12]} />
          </mesh>
          <group ref={kneeRRef} position={[0, -0.43, 0]}>
            <mesh material={materials.joint}>
              <sphereGeometry args={[0.052, 12, 12]} />
            </mesh>
            <mesh position={[0, -0.21, 0]} material={materials.parts.calfR} castShadow>
              <capsuleGeometry args={[0.05, 0.3, 8, 12]} />
            </mesh>
            <mesh position={[0, -0.42, 0.05]} material={materials.joint} castShadow>
              <boxGeometry args={[0.11, 0.07, 0.22]} />
            </mesh>
          </group>
        </group>
      </group>

      {/* Procedural Support Bench for Bulgarian / Elevated variations */}
      {showBench ? (
        <group>
          <mesh position={[0, 0.42, -0.68]} material={materials.plate} castShadow receiveShadow>
            <boxGeometry args={[0.56, 0.08, 0.34]} />
          </mesh>
          <mesh position={[-0.22, 0.21, -0.68]} material={materials.metal}>
            <boxGeometry args={[0.05, 0.42, 0.05]} />
          </mesh>
          <mesh position={[0.22, 0.21, -0.68]} material={materials.metal}>
            <boxGeometry args={[0.05, 0.42, 0.05]} />
          </mesh>
        </group>
      ) : null}
    </group>
  );
};

// ============================================================================
// R3F Child: Grounded Studio Stage (Mat + Contact Shadow + Crimson Rim Ring)
// ============================================================================
const StudioStage: React.FC = () => {
  const shadowTex = useMemo(() => createContactShadowTexture(), []);

  useEffect(() => {
    return () => {
      shadowTex?.dispose();
    };
  }, [shadowTex]);

  return (
    <group>
      {/* Seamless studio floor */}
      <mesh rotation={[-Math.PI / 2, 0, 0]} position={[0, -0.02, 0]} receiveShadow>
        <planeGeometry args={[18, 18]} />
        <meshStandardMaterial color="#0D0C10" roughness={0.86} metalness={0.08} />
      </mesh>

      {/* Training mat elevated 0.02 above floor + polygonOffset to avoid Z-fighting */}
      <mesh position={[0, 0.0, 0]} receiveShadow>
        <boxGeometry args={[1.6, 0.024, 2.2]} />
        <meshStandardMaterial
          color="#17161D"
          roughness={0.78}
          metalness={0.1}
          polygonOffset
          polygonOffsetFactor={-1}
          polygonOffsetUnits={-1}
        />
      </mesh>

      {/* Subtle crimson technical reference ring */}
      <mesh rotation={[-Math.PI / 2, 0, 0]} position={[0, 0.015, 0]}>
        <ringGeometry args={[0.52, 0.555, 48]} />
        <meshBasicMaterial
          color="#9B111E"
          transparent
          opacity={0.45}
          polygonOffset
          polygonOffsetFactor={-2}
          polygonOffsetUnits={-2}
        />
      </mesh>

      {/* Grounded radial contact shadow beneath athlete */}
      {shadowTex ? (
        <mesh rotation={[-Math.PI / 2, 0, 0]} position={[0, 0.016, 0]}>
          <planeGeometry args={[1.55, 1.55]} />
          <meshBasicMaterial map={shadowTex} transparent depthWrite={false} opacity={0.62} />
        </mesh>
      ) : null}
    </group>
  );
};

// ============================================================================
// Main Exported Component: ExerciseGuide3DScene (for ExerciseGuideModal)
// ============================================================================
export const ExerciseGuide3DScene: React.FC<ExerciseGuide3DSceneProps> = ({ exercise }) => {
  const [isPlaying, setIsPlaying] = useState(true);
  const [speed, setSpeed] = useState<PlaybackSpeed>(1);
  const [cameraPreset, setCameraPreset] = useState<CameraPreset>('threeQuarter');
  const [presetVersion, setPresetVersion] = useState(0);
  const [phaseLabel, setPhaseLabel] = useState('Demostración 3D activa');

  const isSoftwareGl = useMemo(() => detectSoftwareGl(), []);
  const guide = useMemo(() => resolveTechnicalGuide(exercise), [exercise]);
  const animType = useMemo(() => detectExerciseAnimation(exercise), [exercise]);
  const hasDumbbells = exercise.equipmentType !== 'bodyweight';
  const showBench =
    animType === 'lunge' &&
    `${exercise.id} ${exercise.name}`.toLowerCase().includes('búlgar');

  if (Platform.OS !== 'web') {
    return null;
  }

  const cycleSpeed = () => {
    setSpeed((prev) => (prev === 1 ? 0.5 : prev === 0.5 ? 1.5 : 1));
  };

  return (
    <View style={styles.container}>
      {/* Top Bar: Static Phase Badge + Orbit Hint */}
      <View style={styles.topRow}>
        <View style={styles.phasePill}>
          <Text style={styles.phaseText} numberOfLines={1}>
            {phaseLabel}
          </Text>
        </View>
        <Text style={styles.dragHint}>Arrastra para rotar 360°</Text>
      </View>

      {/* Dedicated WebGL Viewport (zero backdrop-filter over canvas) */}
      <View style={styles.canvasBox}>
        <Canvas
          frameloop={isSoftwareGl ? 'demand' : 'always'}
          dpr={isSoftwareGl ? 1 : [1, 2]}
          shadows={!isSoftwareGl}
          camera={{ position: CAMERA_PRESETS.threeQuarter.pos, fov: 40, near: 0.1, far: 40 }}
          gl={{
            antialias: !isSoftwareGl,
            powerPreference: 'high-performance',
            toneMapping: THREE.ACESFilmicToneMapping,
            toneMappingExposure: 1.15,
            outputColorSpace: THREE.SRGBColorSpace,
          }}
          style={{ width: '100%', height: '100%', display: 'block' }}
        >
          <color attach="background" args={['#0E0D11']} />
          <fog attach="fog" args={['#0E0D11', 6.5, 16]} />

          <StudioEnvironment />
          <SoftwareGlPacer enabled={isSoftwareGl} isPlaying={isPlaying} />

          {/* 3-Point Warm/Cool Studio Rig + Carmine Rim */}
          <hemisphereLight args={['#DDE6FF', '#281014', 0.85]} />
          <directionalLight
            position={[3.4, 5.2, 3.2]}
            intensity={2.2}
            color="#FFF2DF"
            castShadow={!isSoftwareGl}
            shadow-mapSize-width={1024}
            shadow-mapSize-height={1024}
            shadow-camera-left={-2.2}
            shadow-camera-right={2.2}
            shadow-camera-top={2.4}
            shadow-camera-bottom={-0.6}
            shadow-bias={-0.0005}
            shadow-normalBias={0.02}
          />
          <directionalLight position={[-3.2, 2.5, 2.0]} intensity={0.8} color="#9BB6F0" />
          <pointLight position={[0, 1.8, -2.4]} intensity={4.5} distance={7} color="#E63946" />

          <StudioStage />

          <BiomechanicalAthlete
            animType={animType}
            hasDumbbells={hasDumbbells}
            showBench={showBench}
            eccentricSeconds={guide.tempoEccentricSeconds}
            isometricSeconds={guide.tempoIsometricSeconds}
            concentricSeconds={guide.tempoConcentricSeconds}
            isPlaying={isPlaying}
            speed={speed}
            onPhaseChange={setPhaseLabel}
          />

          <CameraRig
            preset={cameraPreset}
            presetVersion={presetVersion}
            isSoftwareGl={isSoftwareGl}
          />
        </Canvas>
      </View>

      {/* Unified Compact Bottom Control Dock (Zero Viewport Occlusion) */}
      <View style={styles.bottomDock}>
        <View style={styles.dockGroup}>
          <Pressable
            onPress={() => setIsPlaying((p) => !p)}
            style={[styles.dockBtn, isPlaying && styles.dockBtnActive]}
          >
            {isPlaying ? (
              <Pause size={13} color={Palette.paper} />
            ) : (
              <Play size={13} color={Palette.paper} />
            )}
            <Text style={styles.dockBtnText}>{isPlaying ? 'Pausar' : 'Reproducir'}</Text>
          </Pressable>

          <Pressable onPress={cycleSpeed} style={styles.dockBtn}>
            <Gauge size={13} color={Palette.champagne} />
            <Text style={styles.dockBtnText}>{speed}×</Text>
          </Pressable>
        </View>

        <View style={styles.dockGroup}>
          <Eye size={13} color={Palette.textTertiary} />
          {(['threeQuarter', 'side', 'front'] as CameraPreset[]).map((presetKey) => {
            const active = cameraPreset === presetKey;
            return (
              <Pressable
                key={presetKey}
                onPress={() => {
                  setCameraPreset(presetKey);
                  setPresetVersion((v) => v + 1);
                }}
                style={[styles.camPill, active && styles.camPillActive]}
              >
                <Text style={[styles.camPillText, active && styles.camPillTextActive]}>
                  {CAMERA_PRESETS[presetKey].label}
                </Text>
              </Pressable>
            );
          })}
          <Pressable
            onPress={() => {
              setCameraPreset('threeQuarter');
              setPresetVersion((v) => v + 1);
            }}
            style={styles.resetCamBtn}
          >
            <RotateCcw size={12} color={Palette.textSecondary} />
          </Pressable>
        </View>
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    borderRadius: Radii.xl,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    backgroundColor: '#0E0D11',
    overflow: 'hidden',
  },
  topRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 8,
    paddingHorizontal: 12,
    paddingVertical: 9,
    borderBottomWidth: 1,
    borderBottomColor: Palette.borderSubtle,
    backgroundColor: Palette.matte,
  },
  phasePill: {
    flexShrink: 1,
    backgroundColor: Palette.redTint,
    borderWidth: 1,
    borderColor: Palette.redBorderTint,
    borderRadius: Radii.sm,
    paddingHorizontal: 9,
    paddingVertical: 4,
  },
  phaseText: {
    color: Palette.paper,
    fontSize: 11,
    fontWeight: '700',
    fontFamily: Fonts.sans,
  },
  dragHint: {
    color: Palette.textTertiary,
    fontSize: 11,
    fontWeight: '600',
  },
  canvasBox: {
    width: '100%',
    height: 250,
    backgroundColor: '#0E0D11',
  },
  bottomDock: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 8,
    paddingHorizontal: 12,
    paddingVertical: 9,
    borderTopWidth: 1,
    borderTopColor: Palette.borderSubtle,
    backgroundColor: Palette.matte,
  },
  dockGroup: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
  },
  dockBtn: {
    minHeight: 32,
    paddingHorizontal: 10,
    borderRadius: Radii.sm,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 5,
  },
  dockBtnActive: {
    backgroundColor: Palette.burgundy,
    borderColor: Palette.red,
  },
  dockBtnText: {
    color: Palette.paper,
    fontSize: 12,
    fontWeight: '600',
    fontVariant: ['tabular-nums'],
  },
  camPill: {
    minHeight: 30,
    paddingHorizontal: 8,
    borderRadius: Radii.sm,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    alignItems: 'center',
    justifyContent: 'center',
  },
  camPillActive: {
    backgroundColor: Palette.burgundy,
    borderColor: Palette.red,
  },
  camPillText: {
    color: Palette.textSecondary,
    fontSize: 11,
    fontWeight: '600',
  },
  camPillTextActive: {
    color: Palette.paper,
    fontWeight: '700',
  },
  resetCamBtn: {
    width: 30,
    height: 30,
    borderRadius: Radii.sm,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
