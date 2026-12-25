      *>--- conformance-case
      *> id: program-id-common-and-initial-alone-85
      *> rules: [1985-FMT-X.3.1.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The format of §1985:X.3.1.2 with COMMON alone and INITIAL
      *> alone, without the optional words IS and PROGRAM. The sibling
      *> FPIDS calls FPIDC twice, which only the COMMON clause allows
      *> (§1985:X.1.3.8.1); its data keep their state, 1 then 2. FPIDI
      *> is called twice and is in its initial state each time
      *> (§1985:X.2.4.2): 1 and 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPIDM.
       PROCEDURE DIVISION.
       P-1.
           CALL "FPIDS".
           CALL "FPIDI".
           CALL "FPIDI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPIDS.
       PROCEDURE DIVISION.
       P-1.
           CALL "FPIDC".
           CALL "FPIDC".
           EXIT PROGRAM.
       END PROGRAM FPIDS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPIDC COMMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC X VALUE "1".
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "COMMON " N.
           MOVE "2" TO N.
           EXIT PROGRAM.
       END PROGRAM FPIDC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPIDI INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC X VALUE "1".
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "INITIAL " N.
           MOVE "2" TO N.
           EXIT PROGRAM.
       END PROGRAM FPIDI.
       END PROGRAM FPIDM.
