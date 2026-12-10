## PB6973: change history leaves the comments of src/ and tests/

The third PB6973 landing, Fable tooling review change 7. Thirty-six Sonnet slices rewrote the history in the comments of 1,849
files under src/ and tests/ (dates, wave and run ids, past-tense narration, ids of defect and analysis notes) into present-tense
statements of what the code does and why; `comment_history.py same HEAD src tests` proves every changed file differs in
comments only. Marks fell from 19,703 to 5,832: 5,792 sit in the 219 files that open branches also change, left for a pass after
they land, and 40 are spec quotations the scanner reads as past tense. A first run found almost nothing because its slice lists
carried CRLF and `comment_history.py` scanned the resulting non-existent paths as zero marks; the scanner now refuses a path that
names nothing.
