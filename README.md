# Physics Programming — student materials (77641)

Student materials for the first-year course **77641 Physics Programming
(Julia + Python)**: the orientation chapter, the lecture books through
revised Chapter 8, and the standalone [Week 9 materials](#week-9-tables-joins-and-measurements).
Lecture notes and assignments through Week 9 are available in English,
Hebrew, and Arabic.

## Start here

You can read everything with no software installed.

- **Lecture book through revised Chapter 8:** [English](classnotes/notes-en/main-through-ch08.pdf) ·
  [עברית](classnotes/notes-he/main-through-ch08.pdf) ·
  [العربية](classnotes/notes-ar/main-through-ch08.pdf).
- **Homework and bonus:** `week-N/HW{N}-{lang}.pdf`, `week-N/Bonus{N}-{lang}.pdf`,
  `week-N/Bonus{N}-averaging-{lang}.pdf` (the Week 4 optional extra).
  Homework is submitted on the course **Moodle** page. Weeks 2–5 use complete
  core programs in CodeRunner; Week 6 uses function definitions. Follow the
  submission instructions on each assignment sheet.
- **Slides:** `week-N/presentation/` (Weeks 0–3 and Week 8).
- **Recitation book:** `recitations/recitation-{lang}/main.pdf` (through Week 5).
- **Julia reference:** [four-page cheatsheet](reference/julia-cheatsheet.pdf)
  (English), including `do` blocks and the semester packages. It also covers
  planned later-week tools; it does not expand the current exam syllabus.

File checksums are recorded in [`RELEASE.json`](RELEASE.json).

There is a one-page web index with the same links at
[nshaviv.github.io/physprog](https://nshaviv.github.io/physprog/).

## Running the code (optional)

The [Week 3 Julia examples](examples/week03-examples.jl) collect the lecture
snippets, including the Euler trajectory plot. The
[Week 4 examples](examples/week04-examples.jl) cover matrices, nested loops,
`while` loops, and rotations; the four keyboard-input examples there are also
split into standalone scripts under `examples/week04_readline_examples/`, which
run cleanly from a terminal. Run each complete `begin … end`
or `let … end` block in the Julia REPL or send it from VS Code with Shift+Enter. These examples
are intended for interactive use; running the file as a standalone script uses
different loop-variable rules.

The [Week 6 Julia examples](examples/week06-examples.jl) cover functions as
arguments, complex numbers, dispatch, tuples, and collection operations. Run
them section by section: several calls deliberately demonstrate errors and
will stop a whole-file run.

HW6 has four separate CodeRunner submissions, A–D. Submit only the function
definitions requested in each part; earlier helpers are supplied in B–D.
Reported distance and angle use four decimal places. See the assignment for
the exact submission contents.

The [Bonus 6 background examples](examples/week06-bonus-background.jl) accompany
the self-contained phasor/interference preamble before the slit exercise.
This physics is optional and unexamined. The required Week 6 chapter ends with
`map`/`filter`/`filter!`; piping begins in Week 7.

The [Week 7 Julia examples](examples/week07-examples.jl) cover piping,
linear systems, and least squares. HW7 includes a
[Julia starter](week-7/hw07-starter.jl) and a
[pipeline template](week-7/hw07-pipeline-template.txt).
For Bonus 7, download the [starter](week-7/bonus07-starter.jl),
[driver](week-7/bonus07-run.jl), and [plot helper](week-7/bonus07-plot.jl)
into the same folder.

### Week 8: Minimization and nonlinear fitting

| Material | English | Hebrew | Arabic |
|---|---|---|---|
| Revised Chapter 8 | [PDF](week-8/Chapter8-en.pdf) | [PDF](week-8/Chapter8-he.pdf) | [PDF](week-8/Chapter8-ar.pdf) |
| Slides | [Slides](week-8/presentation/lecture.html) | [Slides](week-8/presentation/lecture-he.html) | [Slides](week-8/presentation/lecture-ar.html) |
| Notebook | [Notebook](week-8/notebooks/lecture_08-en.ipynb) | [Notebook](week-8/notebooks/lecture_08-he.ipynb) | [Notebook](week-8/notebooks/lecture_08-ar.ipynb) |
| Homework | [PDF](week-8/HW8-en.pdf) | [PDF](week-8/HW8-he.pdf) | [PDF](week-8/HW8-ar.pdf) |
| Homework starter | [Julia](week-8/hw08-starter.jl) | [Julia](week-8/hw08-starter-he.jl) | [Julia](week-8/hw08-starter-ar.jl) |
| Quiz | [PDF](week-8/quiz/quiz-week08-en.pdf) | [PDF](week-8/quiz/quiz-week08-he.pdf) | [PDF](week-8/quiz/quiz-week08-ar.pdf) |
| Bonus: The Fastest Path Bends | [PDF](week-8/Bonus8-en.pdf) | [PDF](week-8/Bonus8-he.pdf) | [PDF](week-8/Bonus8-ar.pdf) |
| Bonus starter | [Julia](week-8/bonus08-starter.jl) | [Julia](week-8/bonus08-starter-he.jl) | [Julia](week-8/bonus08-starter-ar.jl) |

The revised chapter is also available in [Russian](week-8/Chapter8-ru.pdf).
The [revised Julia lecture script](examples/week08-examples-revised.jl) follows
the new examples, from scalar descent through the oscillator fit. Run it from
the repository root with `julia --project=. examples/week08-examples-revised.jl`.

The [examples for the slides](examples/week08-examples.jl) and the earlier
[1D-first examples](examples/week08-examples-1d.jl)
([Hebrew](examples/week08-examples-he.jl) · [Arabic](examples/week08-examples-ar.jl))
remain available.

The homework and quiz use CodeRunner. The optional bonus uses Optim and
asks for one PNG plot in the regular Moodle assignment.

### Week 9: Tables, joins, and measurements

| Material | English | Hebrew | Arabic |
|---|---|---|---|
| Chapter 9 | [PDF](week-9/Chapter9-en.pdf) | [PDF](week-9/Chapter9-he.pdf) | [PDF](week-9/Chapter9-ar.pdf) |
| Lecture notebook | [Notebook](week-9/notebooks/lecture_09-en.ipynb) | [Notebook](week-9/notebooks/lecture_09-he.ipynb) | [Notebook](week-9/notebooks/lecture_09-ar.ipynb) |
| Homework: A Gradebook with Two Sources | [PDF](week-9/HW9-en.pdf) | [PDF](week-9/HW9-he.pdf) | [PDF](week-9/HW9-ar.pdf) |
| Optional bonus: When Two Thermometers Disagree | [PDF](week-9/Bonus9-en.pdf) | [PDF](week-9/Bonus9-he.pdf) | [PDF](week-9/Bonus9-ar.pdf) |

For the homework, keep [`hw09-starter.jl`](week-9/hw09-starter.jl),
[`grades.csv`](week-9/grades.csv), and [`reserve_service.csv`](week-9/reserve_service.csv)
in one folder. Copy the starter to `hw09.jl` and complete the three functions,
beginning with the join. For the optional bonus, use
[`temperature-readings.csv`](week-9/temperature-readings.csv).

Run the [Julia lecture examples](examples/week09-examples.jl) from the repository
root with `julia --project=. examples/week09-examples.jl`. Add `--extras` to
run the additional join and lamp examples.

To run the examples, install Julia and the recorded environment — see
[STUDENT_SETUP.md](STUDENT_SETUP.md), and [INSTALL.md](INSTALL.md) for common
installation problems (for example, telling VS Code where Julia is), plus the
[Julia and VS Code FAQ](FAQ.md). If Git is
not installed, use the repository's **Code → Download ZIP** button instead of
cloning. The notebooks under
`week-N/notebooks/` are optional interactive companions; each one already carries
its saved outputs. They read their data from `assets/data/` or `examples/data/`
and their figures from `assets/figures/`. You can keep your own scripts outside this folder; see
*Working from your own folder* in [STUDENT_SETUP.md](STUDENT_SETUP.md) for how to
use the course environment and data from anywhere.

## Layout

```
classnotes/notes-{en,he,ar}/main-through-ch08.pdf   revised lecture book
recitations/recitation-{en,he,ar}/main.pdf     recitation book
further-reading/                               optional self-study companion
week-0-intro/  week-1/ … week-9/             per-week materials
    presentation/        Reveal slides
    HWn-{lang}.pdf        released homework assignments (Weeks 1–9)
    Bonusn-{lang}.pdf     optional bonus assignment
    notebooks/            lecture_nn-{lang}.ipynb, recitation_nn-{lang}.ipynb
assets/figures/  assets/data/                  figures and CSV data
examples/                                      runnable Julia example scripts
reference/julia-cheatsheet.pdf                  four-page semester reference
Project.toml  Manifest.toml  STUDENT_SETUP.md  verify_environment.jl
```
