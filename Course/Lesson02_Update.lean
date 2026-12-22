import Course.Model

set_option autoImplicit false
namespace Course.Lesson02
open Course.Model
noncomputable section

/-!
# 02. Два снимка одного такта

Контроллер получил новую поправку, но машина ещё не проехала ни сантиметра.
Какие данные стоит сравнить до обновления и после? Смысл задачи в том,
чтобы различать равенство одной координаты и равенство всех данных.

Запись { s with ... } создаёт значение того же типа. В нём перечисленные
поля получают новые значения, остальные берутся из s. Само s доступно
и после обновления. В выражении можно видеть оба снимка одновременно.
-/

-- Отдельный опыт. Оператор уточнил курс, не задавая заново остальные поля.
def corrected (s : State) (angle : ℝ) : State :=
  { s with heading := angle }

section
variable (s : State) (angle : ℝ)
#check corrected s
#check corrected s angle
#reduce (corrected s angle).y
#reduce (corrected s angle).heading
end

/- У corrected s остался один аргумент. У corrected s angle уже есть поля.
В выводе #reduce запись s.1 обозначает первое поле s.y. Курс теперь
angle. Из этого описания нельзя заключать, что angle был равен s.heading.

В step встречается та же конструкция с другой величиной. Для экспериментов
этого урока назовём запись поправки remember. Значение f уже дано, правило
его расчёта будет предметом урока 05.
-/
def remember (s : State) (f : ℝ) : State :=
  { s with filtered := f }

-- let даёт имя промежуточному результату. После последней строки
-- возвращается пара из значения до записи и значения после неё.
def history (s : State) (f : ℝ) : ℝ × ℝ :=
  let t := remember s f
  (s.filtered, t.filtered)

#check history
#check (history (State.mk 1 0 0.2) 0.3).1

-- В примере у пары тип ℝ × ℝ. Её первое поле .1 относится к старому
-- снимку. Второе поле .2 относится к новому. Оба существуют одновременно.

-- 1. Меняется ли поперечная координата от записи поправки?
-- Моё прочтение …
/-
theorem remember_y (s : State) (f : ℝ) :
    (remember s f).y = s.y := by
-/

-- 2. Как выглядит весь журнал одной записи?
-- Моё прочтение …
/-
theorem history_values (s : State) (f : ℝ) :
    history s f = (s.filtered, f) := by
-/

-- 3. Две последовательные записи без движения. Важна ли первая
-- для конечного снимка? Сравниваются уже два объекта типа State.
-- Моё прочтение …
/-
theorem last_write (s : State) (f g : ℝ) :
    remember (remember s f) g = remember s g := by
-/

end
end Course.Lesson02
