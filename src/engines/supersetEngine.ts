import { DailyWorkout, Exercise, SessionExecutionMode } from '../types/models';

export interface InterleavedBlock {
  groupKey: string;
  exerciseIndices: number[];
}

export interface ExerciseSlotMeta {
  groupKey: string;
  slotCode: string;
  positionInGroup: number;
  groupSize: number;
}

export interface NextStepResolution {
  allDone: boolean;
  shouldRest: boolean;
  restSeconds: number;
  nextExerciseIndex: number;
  nextSetIndex: number;
  transitionLabel: string;
  isImmediatePartnerSwitch: boolean;
  nextSlotCode?: string;
}

const GROUP_LETTERS = ['A', 'B', 'C', 'D', 'E', 'F'];

export function hasNativeSupersets(exercises: Exercise[]): boolean {
  const counts = new Map<string, number>();
  for (const ex of exercises) {
    if (ex.supersetGroup) {
      counts.set(ex.supersetGroup, (counts.get(ex.supersetGroup) ?? 0) + 1);
    }
  }
  for (const count of counts.values()) {
    if (count >= 2) return true;
  }
  return false;
}

export function getInterleavedBlocks(exercises: Exercise[]): InterleavedBlock[] {
  if (exercises.length === 0) return [];

  const hasExplicit = exercises.some((ex) => Boolean(ex.supersetGroup));
  if (hasExplicit) {
    const blocks: InterleavedBlock[] = [];
    const indexByGroup = new Map<string, number>();
    exercises.forEach((ex, idx) => {
      const key = ex.supersetGroup?.trim().toUpperCase() || GROUP_LETTERS[Math.floor(idx / 2)] || 'Z';
      const existingBlockIdx = indexByGroup.get(key);
      if (existingBlockIdx !== undefined) {
        blocks[existingBlockIdx].exerciseIndices.push(idx);
      } else {
        indexByGroup.set(key, blocks.length);
        blocks.push({ groupKey: key, exerciseIndices: [idx] });
      }
    });
    return blocks;
  }

  // Auto-pair exercises into supersets (A: 0-1, B: 2-3, C: 4-5...)
  const blocks: InterleavedBlock[] = [];
  for (let i = 0; i < exercises.length; i += 2) {
    const groupKey = GROUP_LETTERS[Math.floor(i / 2)] ?? `G${Math.floor(i / 2) + 1}`;
    const pair = i + 1 < exercises.length ? [i, i + 1] : [i];
    blocks.push({ groupKey, exerciseIndices: pair });
  }
  return blocks;
}

export function getExerciseSlotMap(exercises: Exercise[]): Record<number, ExerciseSlotMeta> {
  const blocks = getInterleavedBlocks(exercises);
  const map: Record<number, ExerciseSlotMeta> = {};
  for (const block of blocks) {
    block.exerciseIndices.forEach((exIdx, pos) => {
      map[exIdx] = {
        groupKey: block.groupKey,
        slotCode: `${block.groupKey}${pos + 1}`,
        positionInGroup: pos,
        groupSize: block.exerciseIndices.length,
      };
    });
  }
  return map;
}

function findFirstUncompletedSetIndex(ex: Exercise): number {
  return ex.sets.findIndex((s) => !s.isCompleted);
}

export function computeNextStepAfterCompletedSet(
  workoutAfterCompletion: DailyWorkout,
  completedExIdx: number,
  completedSetIdx: number,
  executionMode: SessionExecutionMode
): NextStepResolution {
  const exercises = workoutAfterCompletion.exercises;
  const completedEx = exercises[completedExIdx];
  const defaultRest = completedEx?.sets[completedSetIdx]?.restSeconds ?? 90;

  const allDone =
    exercises.length > 0 &&
    exercises.every((ex) => ex.sets.every((s) => s.isCompleted));

  if (allDone) {
    return {
      allDone: true,
      shouldRest: false,
      restSeconds: 0,
      nextExerciseIndex: completedExIdx,
      nextSetIndex: completedSetIdx,
      transitionLabel: 'Sesión completada',
      isImmediatePartnerSwitch: false,
    };
  }

  if (executionMode === 'interleaved') {
    const blocks = getInterleavedBlocks(exercises);
    const slotMap = getExerciseSlotMap(exercises);
    const currentBlockIdx = blocks.findIndex((b) =>
      b.exerciseIndices.includes(completedExIdx)
    );
    const currentBlock = blocks[currentBlockIdx];

    if (currentBlock && currentBlock.exerciseIndices.length > 1) {
      const posInBlock = currentBlock.exerciseIndices.indexOf(completedExIdx);

      // 1. Check for a partner later in the SAME block that still needs this round
      for (let p = posInBlock + 1; p < currentBlock.exerciseIndices.length; p++) {
        const partnerIdx = currentBlock.exerciseIndices[p];
        const partnerEx = exercises[partnerIdx];
        const partnerNextSet = findFirstUncompletedSetIndex(partnerEx);
        if (partnerNextSet !== -1 && partnerNextSet <= completedSetIdx) {
          const partnerSlot = slotMap[partnerIdx]?.slotCode ?? `${currentBlock.groupKey}${p + 1}`;
          return {
            allDone: false,
            shouldRest: false,
            restSeconds: 0,
            nextExerciseIndex: partnerIdx,
            nextSetIndex: partnerNextSet,
            transitionLabel: `Cambio inmediato · ${partnerSlot} ${partnerEx.name}`,
            isImmediatePartnerSwitch: true,
            nextSlotCode: partnerSlot,
          };
        }
      }

      // 2. Round completed for this block — rest and loop back to first uncompleted in same block
      for (const memberIdx of currentBlock.exerciseIndices) {
        const memberEx = exercises[memberIdx];
        const memberNextSet = findFirstUncompletedSetIndex(memberEx);
        if (memberNextSet !== -1) {
          const slot = slotMap[memberIdx]?.slotCode ?? currentBlock.groupKey;
          return {
            allDone: false,
            shouldRest: true,
            restSeconds: defaultRest,
            nextExerciseIndex: memberIdx,
            nextSetIndex: memberNextSet,
            transitionLabel: `Bloque ${currentBlock.groupKey} · Ronda ${memberNextSet + 1}: ${slot} ${memberEx.name}`,
            isImmediatePartnerSwitch: false,
            nextSlotCode: slot,
          };
        }
      }
    }

    // 3. Current block finished — advance to next block with remaining sets
    for (let offset = 1; offset <= blocks.length; offset++) {
      const nextBlock = blocks[(Math.max(0, currentBlockIdx) + offset) % blocks.length];
      for (const memberIdx of nextBlock.exerciseIndices) {
        const memberEx = exercises[memberIdx];
        const memberNextSet = findFirstUncompletedSetIndex(memberEx);
        if (memberNextSet !== -1) {
          const slot = slotMap[memberIdx]?.slotCode ?? nextBlock.groupKey;
          return {
            allDone: false,
            shouldRest: true,
            restSeconds: defaultRest,
            nextExerciseIndex: memberIdx,
            nextSetIndex: memberNextSet,
            transitionLabel: `Bloque ${nextBlock.groupKey} · ${slot} ${memberEx.name} (Serie ${memberNextSet + 1})`,
            isImmediatePartnerSwitch: false,
            nextSlotCode: slot,
          };
        }
      }
    }
  }

  // Sequential mode (or fallback)
  if (completedEx) {
    const nextInSame = findFirstUncompletedSetIndex(completedEx);
    if (nextInSame !== -1) {
      return {
        allDone: false,
        shouldRest: true,
        restSeconds: defaultRest,
        nextExerciseIndex: completedExIdx,
        nextSetIndex: nextInSame,
        transitionLabel: `${completedEx.name} · Serie ${nextInSame + 1}`,
        isImmediatePartnerSwitch: false,
      };
    }
  }

  for (let offset = 1; offset <= exercises.length; offset++) {
    const idx = (completedExIdx + offset) % exercises.length;
    const ex = exercises[idx];
    const nextSet = findFirstUncompletedSetIndex(ex);
    if (nextSet !== -1) {
      return {
        allDone: false,
        shouldRest: true,
        restSeconds: defaultRest,
        nextExerciseIndex: idx,
        nextSetIndex: nextSet,
        transitionLabel: `${ex.name} · Serie ${nextSet + 1}`,
        isImmediatePartnerSwitch: false,
      };
    }
  }

  return {
    allDone: true,
    shouldRest: false,
    restSeconds: 0,
    nextExerciseIndex: completedExIdx,
    nextSetIndex: completedSetIdx,
    transitionLabel: 'Sesión completada',
    isImmediatePartnerSwitch: false,
  };
}

export function previewNextStep(
  workout: DailyWorkout,
  currentExIdx: number,
  currentSetIdx: number,
  executionMode: SessionExecutionMode
): NextStepResolution {
  const simulated: DailyWorkout = {
    ...workout,
    exercises: workout.exercises.map((ex, i) =>
      i !== currentExIdx
        ? ex
        : {
            ...ex,
            sets: ex.sets.map((s, j) =>
              j !== currentSetIdx ? s : { ...s, isCompleted: true }
            ),
          }
    ),
  };
  return computeNextStepAfterCompletedSet(
    simulated,
    currentExIdx,
    currentSetIdx,
    executionMode
  );
}
