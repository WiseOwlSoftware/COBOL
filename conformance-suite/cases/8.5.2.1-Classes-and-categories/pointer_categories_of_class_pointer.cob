      *>--- conformance-case
      *> id: pointer_categories_of_class_pointer
      *> rules: [GR-8.5.2.1-T2.9,
      *>    2014-GR-8.5.2-T3.8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.1, Table 2: class Pointer has the categories
      *> Data-pointer, Function-pointer and Program-pointer. An item of
      *> each category takes what only its class may take: the address
      *> of a data item, a function or a program, and NULL
      *> (§2023:14.9.39), and is compared for equality with NULL and
      *> with an item of its category (§2023:8.8.4.2.3 SR5).
      *> Fails if one of the three usages does not describe an item of
      *> class pointer: SET or the relation condition is refused, or
      *> its address is not kept. GR-8_5_2_1-T2_9 shows a refusal by
      *> the class.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C8BPFN IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION C8BPFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BPTR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C8BPFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X  PIC X.
       01  D1 USAGE POINTER.
       01  D2 USAGE POINTER.
       01  P1 USAGE PROGRAM-POINTER.
       01  P2 USAGE PROGRAM-POINTER.
       01  F1 USAGE FUNCTION-POINTER TO C8BPFN.
       01  F2 USAGE FUNCTION-POINTER TO C8BPFN.
       PROCEDURE DIVISION.
       MAIN-P.
           SET D1 D2 TO NULL
           SET P1 P2 TO NULL
           SET F1 F2 TO NULL
           PERFORM SHOW-P
           SET D1 TO ADDRESS OF X
           SET P1 TO ADDRESS OF PROGRAM "C8BPSUB"
           SET F1 TO ADDRESS OF FUNCTION C8BPFN
           PERFORM SHOW-P
           SET D2 TO D1
           SET P2 TO P1
           SET F2 TO F1
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           IF D1 = NULL DISPLAY "DATA NULL"
           ELSE DISPLAY "DATA ADDRESS" END-IF
           IF D1 = D2 DISPLAY "DATA EQUAL"
           ELSE DISPLAY "DATA UNEQUAL" END-IF
           IF P1 = NULL DISPLAY "PROGRAM NULL"
           ELSE DISPLAY "PROGRAM ADDRESS" END-IF
           IF P1 = P2 DISPLAY "PROGRAM EQUAL"
           ELSE DISPLAY "PROGRAM UNEQUAL" END-IF
           IF F1 = NULL DISPLAY "FUNCTION NULL"
           ELSE DISPLAY "FUNCTION ADDRESS" END-IF
           IF F1 = F2 DISPLAY "FUNCTION EQUAL"
           ELSE DISPLAY "FUNCTION UNEQUAL" END-IF.
       END PROGRAM C8BPTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BPSUB.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM C8BPSUB.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C8BPFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION C8BPFN.
