      *>--- conformance-case
      *> id: pb7803_prototype_synchronized_same
      *> rules: [SR-13.7.3-2, 2002-SR-13.6.2-2, 2014-SR-13.7.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO SR2 of the linkage section (2002 13.6.2, 2014 13.7.2, 2023
      *> 13.7.3): "The description of the formal parameters and the
      *> returning item that appear in the linkage section of a
      *> function prototype or a program prototype shall match the
      *> description of the formal parameters and the returning item in
      *> the corresponding function definition or program definition".
      *> The prototype's L-A and the definition's D-A both have the
      *> SYNCHRONIZED clause (SYNC is its abbreviation), so they match.
      *> The CALL passes W-A by reference: the program called displays
      *> it and stores "XYZ" in it, which the caller displays.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7803Q IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC X(3) SYNC.
       PROCEDURE DIVISION USING L-A.
       END PROGRAM PB7803Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7803QM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB7803Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(3) SYNC VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL PB7803Q USING W-A
           DISPLAY "W-A=" W-A
           STOP RUN.
       END PROGRAM PB7803QM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7803QD AS "PB7803Q".
       DATA DIVISION.
       LINKAGE SECTION.
       01 D-A PIC X(3) SYNCHRONIZED.
       PROCEDURE DIVISION USING D-A.
       P-MAIN.
           DISPLAY "D-A=" D-A
           MOVE "XYZ" TO D-A
           GOBACK.
       END PROGRAM PB7803QD.
