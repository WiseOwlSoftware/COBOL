      *>--- conformance-case
      *> id: GR-8_6_3-p7
      *> rules: [GR-8.6.3-p7, 2014-GR-8.6.2-p7, 2002-GR-8.6.2-p7,
      *>    GR-13.18.22.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.3, §2014:8.6.2, §2002:8.6.2: "An external item may
      *> be accessed by any runtime element in the run unit that
      *> describes it." "In a run unit, there is only one
      *> representation of an external item."
      *> A function, a factory method, a program and an initial
      *> program describe SHR, and each reads what the one before it
      *> stored. Fails if one of them has a copy of its own, or if the
      *> initial program or CANCEL sets the item to another value.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. EXFN-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHR EXTERNAL.
           05  S1 PIC X(2).
           05  S2 PIC X(3).
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "FN " S1 S2
           MOVE "FF" TO S1
           MOVE "1" TO R
           GOBACK.
       END FUNCTION EXFN-F2.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCL.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHR EXTERNAL.
           05  S1 PIC X(2).
           05  S2 PIC X(3).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "METHOD " S1 S2
           MOVE "MMM" TO S2
           GOBACK.
       END METHOD M.
       END FACTORY.
       END CLASS EXCL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION EXFN-F2
           CLASS EXCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHR EXTERNAL.
           05  W PIC X(5).
       01  J PIC X.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO W
           MOVE FUNCTION EXFN-F2 TO J
           INVOKE EXCL "M"
           DISPLAY "MAIN " W
           CALL "EXINIT"
           CALL "EXINIT"
           CANCEL "EXINIT"
           CALL "EXINIT"
           DISPLAY "MAIN " W
           STOP RUN.
       END PROGRAM EXMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXINIT IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHR EXTERNAL.
           05  Q PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY "INIT " Q
           MOVE "1" TO Q(1:1)
           GOBACK.
       END PROGRAM EXINIT.
