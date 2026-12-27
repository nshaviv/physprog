# Physics Programming · Course 77641

The [course website](https://nshaviv.github.io/physprog/) collects the
notes, notebooks, slides, and assignments for the first-year Julia and
Python course.

## Week 11: Following Mars

The [Week 11 materials](https://nshaviv.github.io/physprog/#week-11)
follow Mars across the sky and include an interactive orbital-angle
calculator. For HW11, choose the handout in
[English](weeks/week-11/homework/HW11-en.pdf),
[Hebrew](weeks/week-11/homework/HW11-he.pdf), or
[Arabic](weeks/week-11/homework/HW11-ar.pdf). Keep
[`hw11-starter.jl`](weeks/week-11/code/hw11-starter.jl) and
[`mars-forward.jl`](weeks/week-11/code/mars-forward.jl) in the same folder.
The handout explains how to run the assignment with just those two Julia files.

## Week 10: Finding roots and following motion

| Material | English | Hebrew | Arabic |
|---|---|---|---|
| Chapter notes | [PDF](weeks/week-10/lecture/Chapter10-en.pdf) | [PDF](weeks/week-10/lecture/Chapter10-he.pdf) | [PDF](weeks/week-10/lecture/Chapter10-ar.pdf) |
| Lecture notebook | [Notebook](weeks/week-10/notebooks/lecture_10-en.ipynb) | [Notebook](weeks/week-10/notebooks/lecture_10-he.ipynb) | [Notebook](weeks/week-10/notebooks/lecture_10-ar.ipynb) |
| Homework: An Orbit from Newton’s Law | [PDF](weeks/week-10/homework/HW10-en.pdf) | [PDF](weeks/week-10/homework/HW10-he.pdf) | [PDF](weeks/week-10/homework/HW10-ar.pdf) |
| Quiz: Two-Dimensional Bisection | [PDF](weeks/week-10/quiz/quiz-week10-en.pdf) | [PDF](weeks/week-10/quiz/quiz-week10-he.pdf) | [PDF](weeks/week-10/quiz/quiz-week10-ar.pdf) |
| Optional bonus: Earth and the Moon | [PDF](weeks/week-10/bonus/Bonus10-en.pdf) | [PDF](weeks/week-10/bonus/Bonus10-he.pdf) | [PDF](weeks/week-10/bonus/Bonus10-ar.pdf) |

Open the Week 10 Reveal.js lecture on the [course website](https://nshaviv.github.io/physprog/#week-10)
or download the standalone HTML in [English](weeks/week-10/presentation/lecture.html),
[Hebrew](weeks/week-10/presentation/lecture-he.html), or [Arabic](weeks/week-10/presentation/lecture-ar.html). Use the
[homework starter](weeks/week-10/homework/hw10-starter.jl) for the assignment.

## Books and setup

- **Lecture books through Chapter 11:** [English](books/classnotes/notes-en/main-through-ch11.pdf) ·
  [עברית](books/classnotes/notes-he/main-through-ch11.pdf) · [العربية](books/classnotes/notes-ar/main-through-ch11.pdf).
- **Recitation notes through Week 5:** [English](books/recitations/recitation-en/main.pdf) ·
  [עברית](books/recitations/recitation-he/main.pdf) · [العربية](books/recitations/recitation-ar/main.pdf).
- **Reference:** [six-page Julia cheatsheet](books/reference/julia-cheatsheet.pdf).
- **Installation:** [Windows](installation/SETUP_WINDOWS.md) ·
  [macOS](installation/SETUP_MACOS.md) · [Julia environment](installation/STUDENT_SETUP.md).

Submit assignments on Moodle following the instructions in each handout.

## Run the code

From the repository root, run the [Week 10 examples](examples/week10-examples.jl)
with `julia --project=. examples/week10-examples.jl`. Add `--plot` to
generate the figures. Earlier scripts sometimes work best section by
section: the Week 6 examples include calls that deliberately raise errors.

Open the notebooks in Jupyter to change the code and rerun it. You can
also read their saved outputs on GitHub.

## Layout

| Folder | Contents |
|---|---|
| [`weeks/`](weeks/) | Weekly notebooks and slides, homework and bonus handouts, and any quizzes |
| [`books/`](books/) | Lecture and recitation books, the Julia reference, and optional reading |
| [`examples/`](examples/) | Runnable Julia examples |
| [`assets/`](assets/) | Shared figures and data |
| [`installation/`](installation/) | Setup guides and the Julia environment check |

`Project.toml` and `Manifest.toml` are at the repository root. Run `julia --project=.`
from there to use the course environment.
