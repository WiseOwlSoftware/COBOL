      *>--- conformance-case
      *> id: pb8242_format_restores_non_finite
      *> rules: [GR-13.18.24.4-11, GR-13.18.24.4-6,
      *>    2014-GR-13.18.24.3-11, 2002-GR-13.16.22.3-11,
      *>    DOC-A.1-85, 2014-DOC-A.1-78, 2002-DOC-B.1-65]
      *> accept: {from: 2002}
      *> constructs: [format-clause-2002]
      *> requires: [A.3-22, A.3-23, A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8242. A floating-point item that holds an
      *> infinity or a NaN is written and "restored to the same
      *> internal representation" (§2023:13.18.24.4 GR11,
      *> §2014:13.18.24.3 GR11, §2002:13.16.22.3 GR11): sign, quiet
      *> bit and payload. No rule of the clause or of WRITE refuses
      *> such a content, so the records after it are written too.
      *> NOT PORTABLE: the contents are the ISO/IEC 60559 bytes
      *> this implementation gives these usages, and an implementor
      *> may exclude them.
      *> Why it can fail: a WRITE with status 30, which stays in
      *> effect for each record after it, or a signaling NaN made
      *> quiet.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8242A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p8242a.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 200 CHARACTERS
           FORMAT NUMERIC DATA.
       01 F-REC.
          05 G-1.
             10 I-1 USAGE FLOAT-LONG.
          05 G-2.
             10 I-2 USAGE COMP-2.
          05 G-3.
             10 I-3 USAGE FLOAT-EXTENDED.
          05 G-4.
             10 I-4 USAGE FLOAT-SHORT.
          05 G-5.
             10 I-5 USAGE COMP-1.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE X"7FF0000000000000" TO G-1 G-2 G-3.
           MOVE X"7F800000" TO G-4 G-5.
           WRITE F-REC.
           DISPLAY "WRITE PLUS-INFINITY " FS.
           MOVE X"FFF0000000000000" TO G-1 G-2 G-3.
           MOVE X"FF800000" TO G-4 G-5.
           WRITE F-REC.
           DISPLAY "WRITE MINUS-INFINITY " FS.
           MOVE X"7FF8000000000005" TO G-1 G-2 G-3.
           MOVE X"7FC00005" TO G-4 G-5.
           WRITE F-REC.
           DISPLAY "WRITE QUIET-NAN " FS.
           MOVE X"FFFFFFFFFFFFFFFF" TO G-1 G-2 G-3.
           MOVE X"FFFFFFFF" TO G-4 G-5.
           WRITE F-REC.
           DISPLAY "WRITE NEGATIVE-NAN " FS.
           MOVE X"7FF0000000000001" TO G-1 G-2 G-3.
           MOVE X"7F800001" TO G-4 G-5.
           WRITE F-REC.
           DISPLAY "WRITE SIGNALING-NAN " FS.
           MOVE -2 TO I-1 I-2 I-3 I-4 I-5.
           WRITE F-REC.
           DISPLAY "WRITE ORDINARY " FS.
           MOVE 3 TO I-1 I-2 I-3 I-4 I-5.
           WRITE F-REC.
           DISPLAY "WRITE ORDINARY " FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE LOW-VALUES TO F-REC.
           READ F AT END DISPLAY "END" END-READ.
           IF FS = "00" AND G-1 = X"7FF0000000000000" AND G-2 = G-1
               AND G-3 = G-1 AND G-4 = X"7F800000" AND G-5 = G-4
               DISPLAY "PLUS-INFINITY SAME"
           ELSE DISPLAY "PLUS-INFINITY CHANGED " FS END-IF.
           MOVE LOW-VALUES TO F-REC.
           READ F AT END DISPLAY "END" END-READ.
           IF FS = "00" AND G-1 = X"FFF0000000000000" AND G-2 = G-1
               AND G-3 = G-1 AND G-4 = X"FF800000" AND G-5 = G-4
               DISPLAY "MINUS-INFINITY SAME"
           ELSE DISPLAY "MINUS-INFINITY CHANGED " FS END-IF.
           MOVE LOW-VALUES TO F-REC.
           READ F AT END DISPLAY "END" END-READ.
           IF FS = "00" AND G-1 = X"7FF8000000000005" AND G-2 = G-1
               AND G-3 = G-1 AND G-4 = X"7FC00005" AND G-5 = G-4
               DISPLAY "QUIET-NAN SAME"
           ELSE DISPLAY "QUIET-NAN CHANGED " FS END-IF.
           MOVE LOW-VALUES TO F-REC.
           READ F AT END DISPLAY "END" END-READ.
           IF FS = "00" AND G-1 = X"FFFFFFFFFFFFFFFF" AND G-2 = G-1
               AND G-3 = G-1 AND G-4 = X"FFFFFFFF" AND G-5 = G-4
               DISPLAY "NEGATIVE-NAN SAME"
           ELSE DISPLAY "NEGATIVE-NAN CHANGED " FS END-IF.
           MOVE LOW-VALUES TO F-REC.
           READ F AT END DISPLAY "END" END-READ.
           IF FS = "00" AND G-1 = X"7FF0000000000001" AND G-2 = G-1
               AND G-3 = G-1 AND G-4 = X"7F800001" AND G-5 = G-4
               DISPLAY "SIGNALING-NAN SAME"
           ELSE DISPLAY "SIGNALING-NAN CHANGED " FS END-IF.
           READ F AT END DISPLAY "END" END-READ.
           IF I-1 = -2 AND I-2 = -2 AND I-3 = -2 AND I-4 = -2
               AND I-5 = -2 DISPLAY "ORDINARY SAME"
           ELSE DISPLAY "ORDINARY CHANGED" END-IF.
           READ F AT END DISPLAY "END" END-READ.
           IF I-1 = 3 AND I-2 = 3 AND I-3 = 3 AND I-4 = 3
               AND I-5 = 3 DISPLAY "ORDINARY SAME"
           ELSE DISPLAY "ORDINARY CHANGED" END-IF.
           READ F AT END DISPLAY "END OF FILE" END-READ.
           CLOSE F.
           STOP RUN.
