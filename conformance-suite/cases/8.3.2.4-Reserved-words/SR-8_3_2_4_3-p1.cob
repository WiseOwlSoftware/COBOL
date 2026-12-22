      *>--- conformance-case
      *> id: SR-8_3_2_4_3-p1
      *> rules: [SR-8.3.2.4.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.4.3: an optional word may be written or left out; the two
      *> spellings give the same result.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTWRD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A   PIC IS 9(3) VALUE IS 5.
       01 B   PICTURE 9(3) VALUE 5.
       01 A-E PIC ZZ9.
       01 B-E PIC ZZ9.
       01 S-1 PIC X(2).
       01 S-2 PIC X(2).
       PROCEDURE DIVISION.
           IF A IS GREATER THAN 4 THEN
               DISPLAY "GT1"
           END-IF
           IF B GREATER 4
               DISPLAY "GT2"
           END-IF
           IF A IS EQUAL TO B
               DISPLAY "EQ1"
           END-IF
           IF A EQUAL B
               DISPLAY "EQ2"
           END-IF
           ADD 996 TO A ON SIZE ERROR
               DISPLAY "SIZE1"
           END-ADD
           ADD 996 TO B SIZE ERROR
               DISPLAY "SIZE2"
           END-ADD
           ADD 10 TO A NOT ON SIZE ERROR
               DISPLAY "OK1"
           END-ADD
           ADD 10 TO B NOT SIZE ERROR
               DISPLAY "OK2"
           END-ADD
           STRING "ABCD" DELIMITED BY "C" INTO S-1
           STRING "ABCD" DELIMITED "C" INTO S-2
           DISPLAY S-1 "/" S-2
           MOVE A TO A-E
           DISPLAY A-E
           MOVE B TO B-E
           DISPLAY B-E
           STOP RUN.
