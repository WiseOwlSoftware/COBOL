      *>--- conformance-case
      *> id: 2002-GR-14_1_3-10-2
      *> rules: [2002-GR-14.1.3-10, 2002-SR-14.8.4.2-19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR10: an argument passed by value is the
      *> sending operand and a record allocated for the formal
      *> parameter the receiving one of, "if the formal parameter is
      *> of class object or pointer, a SET statement". §2002:14.8.4.2
      *> SR19 allows the classes "numeric, object, or pointer" BY
      *> VALUE. SET takes a reference to an object of BVDERI for a
      *> formal parameter of its superclass BVBASE; the object keeps
      *> its class, so its method answers DERI. The pointer reaches
      *> the data it points to. The called program then sets its own
      *> records to NULL, which leaves the arguments as they were.
       IDENTIFICATION DIVISION.
       CLASS-ID. BVBASE INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. NAME-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       P-1.
           MOVE "BASE" TO R.
       END METHOD NAME-IT.
       END OBJECT.
       END CLASS BVBASE.
       IDENTIFICATION DIVISION.
       CLASS-ID. BVDERI INHERITS FROM BVBASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BVBASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. NAME-IT OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       P-1.
           MOVE "DERI" TO R.
       END METHOD NAME-IT.
       END OBJECT.
       END CLASS BVDERI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYVALOBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BVBASE
           CLASS BVDERI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE OBJECT REFERENCE BVDERI.
       01 P USAGE POINTER.
       01 T PIC X(4) VALUE "TEXT".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE BVDERI "NEW" RETURNING D
           SET P TO ADDRESS OF T
           CALL "BYVALOBS" AS NESTED USING BY VALUE D P
           IF D NOT = NULL
               DISPLAY "OBJECT KEPT OK"
           ELSE
               DISPLAY "OBJECT KEPT WRONG"
           END-IF
           IF P = ADDRESS OF T
               DISPLAY "POINTER KEPT OK"
           ELSE
               DISPLAY "POINTER KEPT WRONG"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYVALOBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE BVBASE.
       01 LP USAGE POINTER.
       01 LT PIC X(4) BASED.
       PROCEDURE DIVISION USING BY VALUE L LP.
       SUB-P.
           INVOKE L "NAME-IT" RETURNING W
           SET ADDRESS OF LT TO LP
           DISPLAY "FORMAL " W " " LT
           SET L TO NULL
           SET LP TO NULL
           GOBACK.
       END PROGRAM BYVALOBS.
       END PROGRAM BYVALOBJ.
