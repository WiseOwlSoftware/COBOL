      *>--- conformance-case
      *> id: 2014-GR-8_8_4_1_1_12-p1
      *> rules: [2014-GR-8.8.4.1.1.12-p1, 2002-GR-8.8.4.1.1.12-p1,
      *>    GR-8.8.4.2.16-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.1.12 p1 (§2002:8.8.4.1.1.12 p1, §2023:8.8.4.2.16
      *> p1): "The operands are equal if they reference the same
      *> address."
      *> GRP-CHILD: a group and its first item begin at one address.
      *> REDEF: so do an item and the item that redefines it. OTHER: the
      *> second item of the group stands two characters further on.
      *> PGM-SAME and PGM-DIFF: the addresses of one program and of two.
      *> Fails if two pointers are equal only when they were set from
      *> the same data item, or if any two are.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTREQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(2) VALUE "AB".
          05 B PIC X(2) VALUE "CD".
       01 R REDEFINES G PIC X(4).
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 PP1 USAGE PROGRAM-POINTER.
       01 PP2 USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P1 TO ADDRESS OF G
           SET P2 TO ADDRESS OF A
           IF P1 = P2 DISPLAY "GRP-CHILD T" ELSE DISPLAY "GRP-CHILD F".
           SET P2 TO ADDRESS OF R
           IF P1 = P2 DISPLAY "REDEF T" ELSE DISPLAY "REDEF F".
           SET P2 TO ADDRESS OF B
           IF P1 = P2 DISPLAY "OTHER T" ELSE DISPLAY "OTHER F".
           SET PP1 TO ADDRESS OF PROGRAM "PTRONE"
           SET PP2 TO ADDRESS OF PROGRAM "PTRONE"
           IF PP1 = PP2 DISPLAY "PGM-SAME T" ELSE DISPLAY "PGM-SAME F".
           SET PP2 TO ADDRESS OF PROGRAM "PTRTWO"
           IF PP1 = PP2 DISPLAY "PGM-DIFF T" ELSE DISPLAY "PGM-DIFF F".
           STOP RUN.
       END PROGRAM PTREQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRONE.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PTRONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRTWO.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PTRTWO.
