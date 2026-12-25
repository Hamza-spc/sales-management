import lwc from '@salesforce/eslint-config-lwc';

export default [
    { ignores: ['**/__tests__/**', '**/coverage/**'] },
    ...lwc.configs.recommended
];
