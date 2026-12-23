      *>--- conformance-case
      *> id: SR-8_8_4_11_3-p2-2
      *> rules: [SR-8.8.4.11.3-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.11.3. A left parenthesis with no right one. A
      *> refusal: WiseOwl refuses the program at 2023 with COBOL5506; a
      *> compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARLFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       01 Y PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
      *> line 10 is the one violation
           IF ((X = 1) AND (Y = 2)
               DISPLAY "T"
           END-IF.
           IF (X = 1) XOR NOT Y = 1
               DISPLAY "C"
           END-IF.
           STOP RUN.
