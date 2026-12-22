      *>--- conformance-case
      *> id: SR-8_8_4_2_5-p1-control
      *> rules: [SR-8.8.4.2.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.5. Control of SR-8_8_4_2_5-p1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D5C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(2) VALUE "15".
       PROCEDURE DIVISION.
           IF 15 = X DISPLAY "EQ" ELSE DISPLAY "NE".
           STOP RUN.
