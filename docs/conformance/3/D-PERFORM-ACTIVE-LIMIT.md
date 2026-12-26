- **D-PERFORM-ACTIVE-LIMIT — how many out-of-line PERFORM statements can be active at once (§2023:14.9.28.4 GR5)**: control returns to
  the end of the PERFORM statement when it reaches the end of the range (GR5), and a GO TO out of the range does not cancel that, so a PERFORM
  whose range is left by GO TO stays active: a later transfer into the range that reaches its end returns there. The standard names no limit and no exception condition for the
  number of active PERFORM statements; its note 1 to the statement mentions a stack overflow on some implementations. **Here each active PERFORM takes stack, and the number of them is
  limited by the 384 MiB stack of the run unit's thread**, the one the activations of programs share: more than one million for a program of a few paragraphs. A loop that leaves a performed range by GO TO every time
  round and never lets one reach its end arrives at the limit; the run unit then ends abnormally (§2023:14.6.12) with exit code 1, its open files are closed (§2023:14.6.11), and the message names
  the cause and the PERFORM statement's line. No exception-name is set, so no USE procedure runs. The remedy in such a program is EXIT PARAGRAPH, or a GO TO within the range.
