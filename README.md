# Stanley

Модель одного такта управления вдоль прямой A–B в Lean 4 с mathlib.
В [Stanley.lean](Stanley.lean) определены модель движения, регулятор и свойство `PreservesStraight`.
Доказательств пока нет.

```sh
lake exe cache get Mathlib.Analysis.SpecialFunctions.Trigonometric.Arctan
lake build
```
