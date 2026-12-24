      *>--- conformance-case
      *> id: pb8450_items_after_a_fixed_table_in_an_element
      *> rules: [GR-8.5.1.11.3-p2, GR-8.5.1.11.2-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8450: an element of a dynamic-capacity table holds
      *> a table with a fixed number of occurrences whose entries hold
      *> a variable-length item, and another variable-length item
      *> follows.
      *>
      *> ISO 8.5.1.11.3: "The persistence of a variable-length data
      *> item is the same as that of a non-variable-length data item."
      *> The entries of the fixed table and the item after it are
      *> different items, so each holds the value last stored in it. A
      *> compiler that gives the item after the table the storage of
      *> the table's second entry displays its value twice.
      *>
      *> 1  dynamic-length items.
      *> 2  a fixed table in a fixed table, an item after each.
      *> 3  dynamic-capacity tables in place of dynamic-length items.
      *> 4  national items.
      *> 5  a REDEFINES between the table and the item after it.
      *> 6  data-pointers beside the items; a pointer is subordinate
      *>    only to a strongly-typed group (13.18.60.3), which is not
      *>    external.
      *>
      *> Each record is in turn a plain one, an external one, one
      *> whose address is taken, and an argument passed BY REFERENCE
      *> whose items the called program stores through its formal
      *> parameter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8450A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 TYPEDEF GLOBAL.
          05 A OCCURS DYNAMIC FROM 1.
             10 F OCCURS 2.
                15 D PIC X DYNAMIC LENGTH.
             10 H PIC X DYNAMIC LENGTH.
       01 S2 TYPEDEF GLOBAL.
          05 A OCCURS DYNAMIC FROM 1.
             10 F OCCURS 2.
                15 E OCCURS 2.
                   20 D PIC X DYNAMIC LENGTH.
                15 G PIC X DYNAMIC LENGTH.
             10 H PIC X DYNAMIC LENGTH.
       01 S3 TYPEDEF GLOBAL.
          05 A OCCURS DYNAMIC FROM 1.
             10 F OCCURS 2.
                15 T OCCURS DYNAMIC FROM 1.
                   20 D PIC 9.
             10 H OCCURS DYNAMIC FROM 1.
                15 M PIC 9.
       01 S4 TYPEDEF GLOBAL.
          05 A OCCURS DYNAMIC FROM 1.
             10 F OCCURS 2.
                15 D PIC N USAGE NATIONAL DYNAMIC LENGTH.
             10 H PIC X DYNAMIC LENGTH.
       01 S5 TYPEDEF GLOBAL.
          05 A OCCURS DYNAMIC FROM 1.
             10 F OCCURS 2.
                15 D PIC X DYNAMIC LENGTH.
             10 B PIC XX.
             10 C REDEFINES B.
                15 C1 PIC X OCCURS 2.
             10 H PIC X DYNAMIC LENGTH.
       01 S6 TYPEDEF STRONG GLOBAL.
          05 A OCCURS DYNAMIC FROM 1.
             10 F OCCURS 2.
                15 D PIC X DYNAMIC LENGTH.
                15 P USAGE POINTER.
             10 H PIC X DYNAMIC LENGTH.
             10 Q USAGE POINTER.
       01 L1 TYPE S1.
       01 X1E EXTERNAL TYPE S1.
       01 R1 TYPE S1.
       01 B1 TYPE S1.
       01 L2 TYPE S2.
       01 X2E EXTERNAL TYPE S2.
       01 R2 TYPE S2.
       01 B2 TYPE S2.
       01 L3 TYPE S3.
       01 X3E EXTERNAL TYPE S3.
       01 R3 TYPE S3.
       01 B3 TYPE S3.
       01 L4 TYPE S4.
       01 X4E EXTERNAL TYPE S4.
       01 R4 TYPE S4.
       01 B4 TYPE S4.
       01 L5 TYPE S5.
       01 X5E EXTERNAL TYPE S5.
       01 R5 TYPE S5.
       01 B5 TYPE S5.
       01 L6 TYPE S6.
       01 R6 TYPE S6.
       01 B6 TYPE S6.
       01 X1 PIC X GLOBAL.
       01 X2 PIC X GLOBAL.
       01 PT USAGE POINTER.
       01 TP TYPEDEF USAGE POINTER TO S6.
       01 PT6 TYPE TP.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "PLAIN".
           MOVE "a" TO D OF L1 (1 1).
           MOVE "b" TO D OF L1 (1 2).
           MOVE "h" TO H OF L1 (1).
           DISPLAY "1 " D OF L1 (1 1) D OF L1 (1 2)
               H OF L1 (1).
           MOVE "a" TO D OF L2 (1 1 1).
           MOVE "b" TO D OF L2 (1 1 2).
           MOVE "c" TO D OF L2 (1 2 1).
           MOVE "d" TO D OF L2 (1 2 2).
           MOVE "e" TO G OF L2 (1 1).
           MOVE "f" TO G OF L2 (1 2).
           MOVE "h" TO H OF L2 (1).
           DISPLAY "2 " D OF L2 (1 1 1) D OF L2 (1 1 2)
               D OF L2 (1 2 1) D OF L2 (1 2 2)
               G OF L2 (1 1) G OF L2 (1 2) H OF L2 (1).
           MOVE 1 TO D OF L3 (1 1 1).
           MOVE 2 TO D OF L3 (1 2 1).
           MOVE 3 TO D OF L3 (1 2 2).
           MOVE 4 TO M OF L3 (1 1).
           DISPLAY "3 " D OF L3 (1 1 1) D OF L3 (1 2 1)
               D OF L3 (1 2 2) M OF L3 (1 1).
           MOVE N"a" TO D OF L4 (1 1).
           MOVE N"b" TO D OF L4 (1 2).
           MOVE "h" TO H OF L4 (1).
           IF D OF L4 (1 1) = N"a" AND D OF L4 (1 2) = N"b"
              AND H OF L4 (1) = "h"
              DISPLAY "4 OK" ELSE DISPLAY "4 ?".
           MOVE "a" TO D OF L5 (1 1).
           MOVE "b" TO D OF L5 (1 2).
           MOVE "xy" TO B OF L5 (1).
           MOVE "h" TO H OF L5 (1).
           DISPLAY "5 " D OF L5 (1 1) D OF L5 (1 2)
               C1 OF L5 (1 1) C1 OF L5 (1 2) H OF L5 (1).
           MOVE "a" TO D OF L6 (1 1).
           MOVE "b" TO D OF L6 (1 2).
           MOVE "h" TO H OF L6 (1).
           SET P OF L6 (1 1) TO ADDRESS OF X1.
           SET P OF L6 (1 2) TO ADDRESS OF X2.
           SET Q OF L6 (1) TO NULL.
           IF D OF L6 (1 1) = "a" AND D OF L6 (1 2) = "b"
              AND H OF L6 (1) = "h"
              AND P OF L6 (1 1) = ADDRESS OF X1
              AND P OF L6 (1 2) = ADDRESS OF X2
              AND Q OF L6 (1) = NULL
              DISPLAY "6 OK" ELSE DISPLAY "6 ?".
           DISPLAY "EXTERNAL".
           MOVE "a" TO D OF X1E (1 1).
           MOVE "b" TO D OF X1E (1 2).
           MOVE "h" TO H OF X1E (1).
           DISPLAY "1 " D OF X1E (1 1) D OF X1E (1 2)
               H OF X1E (1).
           MOVE "a" TO D OF X2E (1 1 1).
           MOVE "b" TO D OF X2E (1 1 2).
           MOVE "c" TO D OF X2E (1 2 1).
           MOVE "d" TO D OF X2E (1 2 2).
           MOVE "e" TO G OF X2E (1 1).
           MOVE "f" TO G OF X2E (1 2).
           MOVE "h" TO H OF X2E (1).
           DISPLAY "2 " D OF X2E (1 1 1) D OF X2E (1 1 2)
               D OF X2E (1 2 1) D OF X2E (1 2 2)
               G OF X2E (1 1) G OF X2E (1 2) H OF X2E (1).
           MOVE 1 TO D OF X3E (1 1 1).
           MOVE 2 TO D OF X3E (1 2 1).
           MOVE 3 TO D OF X3E (1 2 2).
           MOVE 4 TO M OF X3E (1 1).
           DISPLAY "3 " D OF X3E (1 1 1) D OF X3E (1 2 1)
               D OF X3E (1 2 2) M OF X3E (1 1).
           MOVE N"a" TO D OF X4E (1 1).
           MOVE N"b" TO D OF X4E (1 2).
           MOVE "h" TO H OF X4E (1).
           IF D OF X4E (1 1) = N"a" AND D OF X4E (1 2) = N"b"
              AND H OF X4E (1) = "h"
              DISPLAY "4 OK" ELSE DISPLAY "4 ?".
           MOVE "a" TO D OF X5E (1 1).
           MOVE "b" TO D OF X5E (1 2).
           MOVE "xy" TO B OF X5E (1).
           MOVE "h" TO H OF X5E (1).
           DISPLAY "5 " D OF X5E (1 1) D OF X5E (1 2)
               C1 OF X5E (1 1) C1 OF X5E (1 2) H OF X5E (1).
           DISPLAY "ADDRESS OF".
           SET PT TO ADDRESS OF R1.
           MOVE "a" TO D OF R1 (1 1).
           MOVE "b" TO D OF R1 (1 2).
           MOVE "h" TO H OF R1 (1).
           DISPLAY "1 " D OF R1 (1 1) D OF R1 (1 2)
               H OF R1 (1).
           SET PT TO ADDRESS OF R2.
           MOVE "a" TO D OF R2 (1 1 1).
           MOVE "b" TO D OF R2 (1 1 2).
           MOVE "c" TO D OF R2 (1 2 1).
           MOVE "d" TO D OF R2 (1 2 2).
           MOVE "e" TO G OF R2 (1 1).
           MOVE "f" TO G OF R2 (1 2).
           MOVE "h" TO H OF R2 (1).
           DISPLAY "2 " D OF R2 (1 1 1) D OF R2 (1 1 2)
               D OF R2 (1 2 1) D OF R2 (1 2 2)
               G OF R2 (1 1) G OF R2 (1 2) H OF R2 (1).
           SET PT TO ADDRESS OF R3.
           MOVE 1 TO D OF R3 (1 1 1).
           MOVE 2 TO D OF R3 (1 2 1).
           MOVE 3 TO D OF R3 (1 2 2).
           MOVE 4 TO M OF R3 (1 1).
           DISPLAY "3 " D OF R3 (1 1 1) D OF R3 (1 2 1)
               D OF R3 (1 2 2) M OF R3 (1 1).
           SET PT TO ADDRESS OF R4.
           MOVE N"a" TO D OF R4 (1 1).
           MOVE N"b" TO D OF R4 (1 2).
           MOVE "h" TO H OF R4 (1).
           IF D OF R4 (1 1) = N"a" AND D OF R4 (1 2) = N"b"
              AND H OF R4 (1) = "h"
              DISPLAY "4 OK" ELSE DISPLAY "4 ?".
           SET PT TO ADDRESS OF R5.
           MOVE "a" TO D OF R5 (1 1).
           MOVE "b" TO D OF R5 (1 2).
           MOVE "xy" TO B OF R5 (1).
           MOVE "h" TO H OF R5 (1).
           DISPLAY "5 " D OF R5 (1 1) D OF R5 (1 2)
               C1 OF R5 (1 1) C1 OF R5 (1 2) H OF R5 (1).
           SET PT6 TO ADDRESS OF R6.
           MOVE "a" TO D OF R6 (1 1).
           MOVE "b" TO D OF R6 (1 2).
           MOVE "h" TO H OF R6 (1).
           SET P OF R6 (1 1) TO ADDRESS OF X1.
           SET P OF R6 (1 2) TO ADDRESS OF X2.
           SET Q OF R6 (1) TO NULL.
           IF D OF R6 (1 1) = "a" AND D OF R6 (1 2) = "b"
              AND H OF R6 (1) = "h"
              AND P OF R6 (1 1) = ADDRESS OF X1
              AND P OF R6 (1 2) = ADDRESS OF X2
              AND Q OF R6 (1) = NULL
              DISPLAY "6 OK" ELSE DISPLAY "6 ?".
           DISPLAY "BY REFERENCE".
           CALL "PB8450S" AS NESTED USING B1 B2 B3 B4 B5 B6.
           DISPLAY "1 " D OF B1 (1 1) D OF B1 (1 2)
               H OF B1 (1).
           DISPLAY "2 " D OF B2 (1 1 1) D OF B2 (1 1 2)
               D OF B2 (1 2 1) D OF B2 (1 2 2)
               G OF B2 (1 1) G OF B2 (1 2) H OF B2 (1).
           DISPLAY "3 " D OF B3 (1 1 1) D OF B3 (1 2 1)
               D OF B3 (1 2 2) M OF B3 (1 1).
           IF D OF B4 (1 1) = N"a" AND D OF B4 (1 2) = N"b"
              AND H OF B4 (1) = "h"
              DISPLAY "4 OK" ELSE DISPLAY "4 ?".
           DISPLAY "5 " D OF B5 (1 1) D OF B5 (1 2)
               C1 OF B5 (1 1) C1 OF B5 (1 2) H OF B5 (1).
           IF D OF B6 (1 1) = "a" AND D OF B6 (1 2) = "b"
              AND H OF B6 (1) = "h"
              AND P OF B6 (1 1) = ADDRESS OF X1
              AND P OF B6 (1 2) = ADDRESS OF X2
              AND Q OF B6 (1) = NULL
              DISPLAY "6 OK" ELSE DISPLAY "6 ?".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8450S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K1 TYPE S1.
       01 K2 TYPE S2.
       01 K3 TYPE S3.
       01 K4 TYPE S4.
       01 K5 TYPE S5.
       01 K6 TYPE S6.
       PROCEDURE DIVISION USING K1 K2 K3 K4 K5 K6.
       SUB-P.
           MOVE "a" TO D OF K1 (1 1).
           MOVE "b" TO D OF K1 (1 2).
           MOVE "h" TO H OF K1 (1).
           MOVE "a" TO D OF K2 (1 1 1).
           MOVE "b" TO D OF K2 (1 1 2).
           MOVE "c" TO D OF K2 (1 2 1).
           MOVE "d" TO D OF K2 (1 2 2).
           MOVE "e" TO G OF K2 (1 1).
           MOVE "f" TO G OF K2 (1 2).
           MOVE "h" TO H OF K2 (1).
           MOVE 1 TO D OF K3 (1 1 1).
           MOVE 2 TO D OF K3 (1 2 1).
           MOVE 3 TO D OF K3 (1 2 2).
           MOVE 4 TO M OF K3 (1 1).
           MOVE N"a" TO D OF K4 (1 1).
           MOVE N"b" TO D OF K4 (1 2).
           MOVE "h" TO H OF K4 (1).
           MOVE "a" TO D OF K5 (1 1).
           MOVE "b" TO D OF K5 (1 2).
           MOVE "xy" TO B OF K5 (1).
           MOVE "h" TO H OF K5 (1).
           MOVE "a" TO D OF K6 (1 1).
           MOVE "b" TO D OF K6 (1 2).
           MOVE "h" TO H OF K6 (1).
           SET P OF K6 (1 1) TO ADDRESS OF X1.
           SET P OF K6 (1 2) TO ADDRESS OF X2.
           SET Q OF K6 (1) TO NULL.
           GOBACK.
       END PROGRAM PB8450S.
       END PROGRAM PB8450A.
