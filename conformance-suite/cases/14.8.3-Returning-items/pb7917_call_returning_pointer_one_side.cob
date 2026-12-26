      *>--- conformance-case
      *> id: pb7917_call_returning_pointer_one_side
      *> rules: [SR-14.8.3.1-p1, GR-14.9.4.4-3, 2002-SR-13.16.58.2-7,
      *>    2014-SR-13.18.60.2-8, SR-13.18.60.3-8,
      *>    2002-SR-13.16.58.2-8, 2014-SR-13.18.60.2-9,
      *>    SR-13.18.60.3-9]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> kb/Work PB7917. The rule of the test
      *> pb7917_call_returning_one_side_checked asks whether a
      *> returning item is specified, whatever its description: here
      *> it is a data-pointer and a program-pointer, which have no
      *> PICTURE clause. 1 and 2 are called without RETURNING, 3 has
      *> it in the CALL alone, and 4 is the control.
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7917P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       01 P USAGE POINTER.
       01 NM PIC X(12).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "PB7917PPTR" TO NM
           CALL NM
             ON EXCEPTION
               DISPLAY "1 " FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "1 CALLED"
           END-CALL
           MOVE "PB7917PPRG" TO NM
           CALL NM
             ON EXCEPTION
               DISPLAY "2 " FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "2 CALLED"
           END-CALL
           MOVE "PB7917PNO" TO NM
           SET P TO ADDRESS OF W
           CALL NM RETURNING P
             ON EXCEPTION
               DISPLAY "3 " FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "3 CALLED"
           END-CALL
           IF P = ADDRESS OF W DISPLAY "P KEPT"
           ELSE DISPLAY "P CHANGED" END-IF
           MOVE "PB7917PPTR" TO NM
           CALL NM RETURNING P
             ON EXCEPTION
               DISPLAY "4 " FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "4 CALLED"
           END-CALL
           IF P = NULL DISPLAY "P NULL" ELSE DISPLAY "P NOT NULL"
           END-IF
           STOP RUN.
       END PROGRAM PB7917P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7917PPTR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE POINTER.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           DISPLAY "IN PTR"
           SET L TO NULL
           GOBACK.
       END PROGRAM PB7917PPTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7917PPRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           DISPLAY "IN PRG"
           GOBACK.
       END PROGRAM PB7917PPRG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7917PNO.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN NO"
           GOBACK.
       END PROGRAM PB7917PNO.
