## COBOL2144 names a LINE-COUNTER or PAGE-COUNTER addend as written

PB6763. A SUM addend such as `WAMT + LINE-COUNTER OF R1` was refused, as §2023:13.18.54.3 SR6 requires, but the message
quoted `LINE-COUNTEROFR1`: the LINE-COUNTER/PAGE-COUNTER arm of `ReportSectionBinder.ReportSectionNameIn` returned
`dref.GetText()`, which joins tokens without spaces. PB6754 had changed the sum-counter arm of the same method to
`WrittenSource.Of`; this arm was missed. The arm now returns `WrittenSource.Of(dref)`. The method's other returns already
use `WrittenSource.Of` or a single word.

Goldens: `pb6763-sum-line-counter-written-name` and `pb6763-sum-page-counter-written-name`, each refused at 85, 2002, 2014
and 2023, expecting the text `'LINE-COUNTER OF R1', which`. Targeted run: 8 passed, 0 failed (Conformance.trx).
No rows closed: a message-wording defect.
