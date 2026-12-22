      *>--- conformance-case
      *> id: SR-8_8_4_11_3-T5_2
      *> rules: [SR-8.8.4.11.3-T5.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.11.3. A pair of symbols Table 5 does not permit. A
      *> refusal: WiseOwl refuses the program at 2023 with COBOL0001; a
      *> compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T5REF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       01 Y PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
      *> line 10 is the one violation
           IF X = 1 AND OR Y = 2
               DISPLAY "T"
           END-IF.
      *> conforming control
           IF (X = 1) AND NOT Y = 1
               DISPLAY "C"
           END-IF.
           STOP RUN.
