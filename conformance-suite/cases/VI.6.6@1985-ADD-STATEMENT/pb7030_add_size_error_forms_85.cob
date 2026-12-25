      *>--- conformance-case
      *> id: pb7030_add_size_error_forms_85
      *> rules: [1985-FMT-VI.6.6.2, 2002-FMT-14.8.2.1, 2014-FMT-14.9.2.1,
      *>    FMT-14.9.2.2, 2014-GR-14.7.5-p4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.6.2 (§2002:14.8.2.1, §2014:14.9.2.1,
      *> §2023:14.9.2.2) - in each of the three ADD formats the word ON
      *> of ON SIZE ERROR and of NOT ON SIZE ERROR is optional, so both
      *> spellings are legal and mean the same (§1985:VI.6.4.2 p2, p4: on a
      *> size error the receiver keeps its value and the ON SIZE ERROR
      *> imperative runs; otherwise the NOT ON SIZE ERROR one runs).
      *> Format 1 (ADD TO): S holds 5 in a PIC 9, so adding 9 is a size
      *> error with ON (F1A) and without ON (F1B); adding 1 is not
      *> (F1C, F1D) and S ends 7. Format 2 (GIVING): S + 5 into T is a
      *> size error (F2A, F2B, T stays 0), S + 1 is not (F2C, F2D, T 8).
      *> Format 3 (CORRESPONDING): 6 + 7 in X is a size error (F3A, F3B,
      *> X stays 7), then 1 + 7 and 1 + 8 are not (F3C, F3D, X 9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030H2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC 9 VALUE 5.
       01  T PIC 9 VALUE 0.
       01  G1.
           05  X PIC 9 VALUE 6.
       01  G2.
           05  X PIC 9 VALUE 7.
       01  SA PIC X.
       01  TA PIC X.
       01  XA PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 9 TO S
               ON SIZE ERROR DISPLAY "F1A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F1A OK"
           END-ADD.
           ADD 9 TO S
               SIZE ERROR DISPLAY "F1B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F1B OK"
           END-ADD.
           ADD 1 TO S
               ON SIZE ERROR DISPLAY "F1C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F1C OK"
           END-ADD.
           ADD 1 TO S
               SIZE ERROR DISPLAY "F1D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F1D OK"
           END-ADD.
           MOVE S TO SA
           DISPLAY "S " SA.
           ADD S 5 GIVING T
               ON SIZE ERROR DISPLAY "F2A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F2A OK"
           END-ADD.
           ADD S 5 GIVING T
               SIZE ERROR DISPLAY "F2B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F2B OK"
           END-ADD.
           MOVE T TO TA
           DISPLAY "T " TA.
           ADD S 1 GIVING T
               ON SIZE ERROR DISPLAY "F2C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F2C OK"
           END-ADD.
           ADD S 1 GIVING T
               SIZE ERROR DISPLAY "F2D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F2D OK"
           END-ADD.
           MOVE T TO TA
           DISPLAY "T " TA.
           ADD CORRESPONDING G1 TO G2
               ON SIZE ERROR DISPLAY "F3A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F3A OK"
           END-ADD.
           ADD CORR G1 TO G2
               SIZE ERROR DISPLAY "F3B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F3B OK"
           END-ADD.
           MOVE X OF G2 TO XA
           DISPLAY "X " XA.
           MOVE 1 TO X OF G1.
           ADD CORRESPONDING G1 TO G2
               ON SIZE ERROR DISPLAY "F3C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F3C OK"
           END-ADD.
           ADD CORR G1 TO G2
               SIZE ERROR DISPLAY "F3D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F3D OK"
           END-ADD.
           MOVE X OF G2 TO XA
           DISPLAY "X " XA.
           STOP RUN.
