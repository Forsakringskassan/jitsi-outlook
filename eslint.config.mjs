// SPDX-FileCopyrightText: 2025 Försäkringskassan
//
// SPDX-License-Identifier: MIT

import { globalIgnores } from "eslint/config";
import officeAddins from "eslint-plugin-office-addins";
import tsParser from "@typescript-eslint/parser";
import tsEsLint from "typescript-eslint";
import jest from "eslint-plugin-jest";
import json from "@eslint/json";

export default [
  globalIgnores(["dist/**", "node_modules/**", ".vscode/**", "package-lock.json", ".github/**"]),
  {
    files: ["**/*.ts"],
    ...officeAddins.configs["flat/recommended"],
    plugins: {
      "office-addins": officeAddins,
      json,
    },
    languageOptions: {
      parser: tsParser,
    },
  },
  {
    files: ["**/*.test.ts"],
    ...jest.configs["flat/recommended"],
    rules: {
      ...jest.configs["flat/recommended"].rules,
      "jest/prefer-expect-assertions": "off",
    },
  },
  {
    files: ["**/*.json"],
    plugins: { json },
    language: "json/json",
    rules: {
      "json/no-duplicate-keys": "error",
    },
  },
  ...tsEsLint.configs.recommended.map((config) => ({
    ...config,
    files: ["**/*.ts"],
  })),
  {
    files: ["**/*.ts"],
    languageOptions: {
      ecmaVersion: 5,
      sourceType: "script",
      parserOptions: {
        project: ["tsconfig.json"],
        warnOnUnsupportedTypeScriptVersion: false,
      },
      globals: {
        Office: "readonly",
        window: "readonly",
        fetch: "readonly",
      },
    },
    rules: {
      "@typescript-eslint/no-unused-expressions": ["error", {}],
    },
  },
];
