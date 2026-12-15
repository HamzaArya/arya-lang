# Native learner review

Use the invoice quickstart with five developers, including one who works on accounting or business applications. Allow 40 minutes each. Use P01–P05 in the notes. The table below records participant sessions only.

## Moderator preparation

Build the source candidate with `make native` on a machine with a C11 compiler. Put the checkout's `bin` directory on PATH and confirm `command -v arya` points there. Record the compiler identity with `shasum -a 256 .build/independent/arya` from the checkout. The decimal diagnostic in task 3 requires the source candidate. Give each participant a fresh writable directory with [starter.arya](../native/examples/learner-review/starter.arya) named `invoice.arya`. Supply the invoice quickstart from the checkout README and the [getting started guide](getting-started.md).

Share only the tasks below with participants. Ask them to think aloud, let them try each task independently, and note the first place they pause or request help. If someone finishes with a hint, record their initial attempt as well.

## Participant tasks

1. Check and run the invoice. Change its default quantity to four and run it again. What changed in the output?
2. Build an executable named `invoice` and run it with `9007199254740993.01 3`. Explain how the program represents the price. Predict the totals for `1.005 1` and `1.015 1`, then run both and explain where rounding happens.
3. In the multiplication call, replace the quantity operand with the ordinary number `2`. Run `arya check invoice.arya`. Use its message to fix the line so the calculation doubles the price. Show which part of the diagnostic helped.
4. Create a CLI project in a separate directory. Find and run its check and test commands. Explain what is required to build the executable and what is required to run it.

Ask which step took the most effort and what they would change. Record their words alongside the step.

## Moderator answers and scoring

Three items print `Total: 59.85`, four print `Total: 79.80`, and the large invoice prints `Total: 27021597764222979.03`. The program parses the original text into exact decimals, multiplies, then rounds the total once to two places. Half-even gives `1.00` and `1.02` on the two ties. In task 3, the error points to `2`. Parsing `"2"` there gives `Total: 39.90` at the default price.

Record independent, assisted, or incomplete for each task. Note time to first total, exact outputs, hints, the participant's rounding explanation, and the source location they read in task 3. The target is at least four of five completing the run/edit and standalone build unaided, with exact totals for every completed calculation.

| Participant | Run/edit | Exact build and rounding | Diagnostic fix | New project | Time, hints, first obstacle |
| --- | --- | --- | --- | --- | --- |
| P01 | Pending | Pending | Pending | Pending | |
| P02 | Pending | Pending | Pending | Pending | |
| P03 | Pending | Pending | Pending | Pending | |
| P04 | Pending | Pending | Pending | Pending | |
| P05 | Pending | Pending | Pending | Pending | |
