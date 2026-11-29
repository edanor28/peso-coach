import firebaseRulesPlugin from '@firebase/eslint-plugin-security-rules';

export default [
  {
    ignores: ['dist/**/*', 'functions/**/*', 'node_modules/**/*', 'src/**/*', 'scripts/**/*', 'tools/**/*', 'figma-plugin/**/*'],
  },
  firebaseRulesPlugin.configs['flat/recommended'],
];
