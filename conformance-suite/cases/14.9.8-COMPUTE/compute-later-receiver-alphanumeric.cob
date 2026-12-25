      *>--- conformance-case
      *> id: compute-later-receiver-alphanumeric
      *> rules: [SR-14.9.8.3-1, 2014-SR-14.9.7.2-1,
      *>    2002-SR-14.8.7.2-1, 1985-SR-VI.6.8.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: compute-later-receiver-alphanumeric-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.8.3 SR1 (§2014:14.9.7.2 SR1, §2002:14.8.7.2 SR1;
      *> §1985:VI.6.8.3 has the same rule): "Identifier-1 shall
      *> reference either an elementary numeric item or an elementary
      *> numeric-edited item." The first receiver of the marked line is
      *> numeric, the second alphanumeric. Fails if only the first
      *> receiver is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPLRA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "0000".
       01 N PIC 9(4) VALUE 0.
       01 M PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE N X = 2 + 3
           IF N = 5 AND M = 0 DISPLAY "N ONLY" END-IF
           IF N = 5 AND M = 5 DISPLAY "BOTH" END-IF
           STOP RUN.
