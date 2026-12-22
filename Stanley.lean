import Mathlib.Analysis.SpecialFunctions.Trigonometric.Arctan

/- Один такт симулятора при включённом Stanley.
   Прямая A–B совпадает с осью X, движение к +X, Y направлена влево.
   L > 0 — база (м), v ≥ 0 — скорость (м/с), dt > 0 — длительность такта (с).
   Рассматриваем локальную модель при |heading| < π/2. При выходе из этого
   диапазона для следующего такта потребовалась бы обработка направления.
   Идеализация над ℝ без округления double, допусков near и нормализации угла. -/

namespace Stanley

noncomputable section

-- Для прямой вдоль X продольная координата не влияет на управление.
structure State where
  y : ℝ         -- поперечная координата центра задней оси, м
  heading : ℝ   -- курс от +X против часовой стрелки, рад
  filtered : ℝ  -- сохранённая поправка фильтра Stanley, рад

-- Регулятор измеряет отклонение передней оси. В C++ ошибка положительна справа.
def frontError (L : ℝ) (s : State) : ℝ :=
  -(s.y + L * Real.sin s.heading)

-- Ветка для малых скоростей и коэффициент 0.277 взяты из controller.hpp.
def effectiveSpeed (v : ℝ) : ℝ :=
  let kmh := v * 3.6
  if kmh > 1 then 1 + 0.277 * (kmh - 1) else 1

-- Коэффициенты регулятора по умолчанию. На один такт приходится одно
-- обновление фильтра с весом 0.5, в том числе при нулевой скорости.
def nextFiltered (L v : ℝ) (s : State) : ℝ :=
  let raw := Real.arctan (frontError L s / effectiveSpeed v)
  s.filtered + (raw - s.filtered) * 0.5

-- Вход filtered — уже обновлённая поправка. Положительная команда направо.
def command (L : ℝ) (s : State) (filtered : ℝ) : ℝ :=
  let headingError := -s.heading
  let e := |frontError L s|
  let gain := if e > 0.5 then 0.5 else 1 - e
  let limit := 35 * Real.pi / 180
  max (-limit) (min limit (-(headingError + filtered) * gain))

-- Велосипедная модель. Положительный физический угол δ направлен налево.
-- В течение такта угол и скорость постоянны. Сохраняем память контроллера.
def move (L v dt δ : ℝ) (s : State) : State :=
  if δ = 0 then
    { s with y := s.y + v * dt * Real.sin s.heading }
  else
    let θ := s.heading + v * dt * Real.tan δ / L
    { s with
      y := s.y + L / Real.tan δ * (Real.cos s.heading - Real.cos θ)
      heading := θ }

-- Один замкнутый такт. Знак команды меняется на границе с моделью машины.
def step (L v dt : ℝ) (s : State) : State :=
  let f := nextFiltered L v s
  let δ := -(command L s f)
  move L v dt δ { s with filtered := f }

-- Первое свойство. Здесь только формулировки, без доказательств.
def Straight (s : State) : Prop :=
  s.y = 0 ∧ s.heading = 0 ∧ s.filtered = 0

def PreservesStraight : Prop :=
  ∀ (L v dt : ℝ), 0 < L → 0 ≤ v → 0 < dt →
    ∀ s : State, Straight s → Straight (step L v dt s)

theorem straight_after_step
    (L v dt : ℝ)
    (hL : 0 < L)
    (hv : 0 ≤ v)
    (hdt : 0 < dt)
    (s : State)
    (hs : Straight s) :
    Straight (step L v dt s) := by
    set st := step L v dt s with h_st
    unfold step at *
    simp_all



end

end Stanley
