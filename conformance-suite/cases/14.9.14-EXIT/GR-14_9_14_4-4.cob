      *>--- conformance-case
      *> id: GR-14_9_14_4-4
      *> rules: [GR-14.9.14.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.14.4 GR4 (EXIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: in Format 3 of PERFORM the phrase WHEN
      *> EXCEPTION is followed by file-names or INPUT, OUTPUT, IO,
      *> EXTEND; an exception-name follows WHEN directly
      *> (§2023:14.9.28.2 Format 3), so WHEN EXCEPTION EC-SIZE named a
      *> file.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EXITPX.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 W-FLAG PIC 9 VALUE 1.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     PERFORM
000900         DISPLAY "A"
001000         IF W-FLAG = 1
001100             EXIT PERFORM
001200         END-IF
001300         DISPLAY "B"
001400     WHEN EC-SIZE
001500         DISPLAY "X"
001600     FINALLY
001700         DISPLAY "C"
001800     END-PERFORM
001900     DISPLAY "D"
002000     STOP RUN.
