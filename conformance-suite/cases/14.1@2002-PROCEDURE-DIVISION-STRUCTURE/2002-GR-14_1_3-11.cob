      *>--- conformance-case
      *> id: 2002-GR-14_1_3-11
      *> rules: [2002-GR-14.1.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR11: "At all times in the activated element,
      *> references to data-name-1 and to data-name-2 are resolved in
      *> accordance with their description in the linkage section."
      *> The argument is one item of seven characters; the called
      *> program describes the same storage as a number with one
      *> decimal place, a number and two characters. References in it
      *> read and write the storage as it describes it: 123 is 12.3,
      *> 45 is 45, and adding 1 to the first gives 13.3, which the
      *> caller, by its own description, sees as 1334599.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMLDESC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG PIC X(7) VALUE "12345AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "FMLDESCS" USING BY REFERENCE ARG
           DISPLAY "CALLER " ARG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMLDESCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC Z9.9.
       01 E2 PIC Z9.
       LINKAGE SECTION.
       01 F.
          05 F1 PIC 99V9.
          05 F2 PIC 99.
          05 F3 PIC XX.
       PROCEDURE DIVISION USING F.
       SUB-PARA.
           MOVE F1 TO E1
           MOVE F2 TO E2
           DISPLAY "FORMAL " E1 " " E2 " " F3
           ADD 1 TO F1
           MOVE "99" TO F3
           MOVE F1 TO E1
           DISPLAY "FORMAL " E1 " " E2 " " F3
           EXIT PROGRAM.
       END PROGRAM FMLDESCS.
       END PROGRAM FMLDESC.
