# PB6968 ruling: 1985-GR-VII.4.7.4-9, a WRITE with only NOT END-OF-PAGE that prints into the footing area does not transfer

**Verdict: CONFORMS. No code change.** The literal reading (GR18 defines the condition only for a WRITE "with the
END-OF-PAGE phrase", so a NOT-only WRITE never has one and always transfers) is rejected.

**Probe**, `--std 85` on this build (`E:/COBOL-coord/scratch/finish-1985-adjudications/runs/eop-002`; LINAGE IS 6 LINES WITH
FOOTING AT 3; each WRITE carries only NOT END-OF-PAGE): write 1 (LINAGE-COUNTER 2) transfers; writes 2 to 5 (counter 3 to 6,
inside the footing area) do not; write 6 (page overflow, counter 1) does not; write 7 transfers.

**The reading.**
- §1985:VII.4.7.4 GR9 (Amendment 2 text): "If, during the successful execution of a WRITE statement with the NOT END-OF-PAGE
  phrase, the end-of-page condition does not occur, control is transferred to imperative-statement-2 after execution of the
  input-output operation." GR9 treats "the end-of-page condition" as a condition of the WRITE's execution that may be absent
  from a WRITE carrying the NOT phrase.
- §1985:VII.3.7.4 GR1 names the condition without any phrase: "If the FOOTING phrase is not specified, no end-of-page
  condition independent of the page overflow condition exists." The condition is a state of the page that the LINAGE clause
  defines for the file, and the page overflow is one cause of it.
- The literal reading makes one NOT-only WRITE transfer when it enters the footing area (no condition, by GR18) and not when
  it overflows the page (the paragraph after GR18 says "with or without an END-OF-PAGE phrase", so there the condition
  exists). Two causes of one condition would take opposite arms for no stated reason. The reading that keeps them alike takes
  GR18's words "with the END-OF-PAGE phrase" as saying when imperative-statement-1 runs ("the WRITE statement is executed
  and then imperative-statement-1 in the END-OF-PAGE phrase is executed"), not that a file has no footing area until the
  phrase is written.
- The informative text agrees and decides nothing alone: the introduction's item 106 gives the NOT END-OF-PAGE phrase
  "procedures to be executed when an end-of-page condition does not exist for the WRITE statement", and the substantive
  changes' item 20 gives it "only upon successful execution of a WRITE statement in which the end-of-page condition does not
  occur".

**Refutation reasoning (written for the review lane to attack).**
- Strongest attack: "the condition is defined once, in GR18, with the END-OF-PAGE phrase in its definition; the contrast with
  the overflow paragraph ('with or without') shows the omission is deliberate." Reply: the overflow paragraph defines a
  separate "automatic page overflow condition", which GR1 treats as a cause of the end-of-page condition; the contrast shows
  the page transfer needs no phrase, which GR18 never had to say, since the footing area causes no transfer, only the
  imperative. GR17 ("a WRITE statement with the END-OF-PAGE phrase", the logical end) is worded the same way and nobody reads
  it as limiting the logical end to such WRITEs.
- If the attack held, the observable difference is the probe's writes 2 to 5 running imperative-statement-2. The
  implementation takes the not-transfer arm for every phrase combination (both phrases, EOP only, NOT only), so the two
  phrases never disagree about the same WRITE; the 2023 text (GR26 and GR28) drops the "with the phrase" qualifier and states
  the same behaviour, a consistency point the verdict does not rest on, since each edition stands on its own text.
- This is an ambiguity of the 1985 text, not latitude. The choice made is recorded in `docs/conformance/4/NOT-EOP-FOOTING-1985.md`.

Citation checks run this session (`python scripts/spec/cite.py --check`): `§1985:VII.4.7.4 GR9` and `§1985:VII.4.7.4 GR18`
each printed OK with its quoted text.
