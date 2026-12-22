      *>--- conformance-case
      *> id: pb8104_initialize_replacing_by_address
      *> rules: [SR-14.9.20.3-4, GR-14.9.20.4-4, GR-14.9.20.4-6,
      *>     2002-SR-14.8.19.2-3, 2014-SR-14.9.19.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> For data-pointer and program-pointer "a SET statement with
      *> identifier-2 as the sending operand and an item of the specified
      *> category as the receiving operand shall be valid" (2002:14.8.19.2
      *> SR3, 2014:14.9.19.2 SR3, 2023:14.9.20.3 SR4), and SET takes an
      *> address-identifier, which is an identifier (format 9). Each
      *> pointer then holds the address identifier-2 names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8104J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ABC".
       01 V BASED PIC X(3).
       01 DP1 USAGE POINTER.
       01 DP2 USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE DP1 DP2 PP REPLACING
               DATA-POINTER DATA BY ADDRESS OF X
               PROGRAM-POINTER DATA BY ADDRESS OF PROGRAM "PB8104K"
           IF DP1 = ADDRESS OF X AND DP2 = ADDRESS OF X
               DISPLAY "ADDRESS OF X"
           ELSE
               DISPLAY "ANOTHER ADDRESS"
           END-IF
           SET ADDRESS OF V TO DP2
           DISPLAY "V " V
           CALL PP USING X
           END-CALL
           STOP RUN.
       END PROGRAM PB8104J.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8104K.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(3).
       PROCEDURE DIVISION USING LR.
       SUB-PARA.
           DISPLAY "SUB " LR
           GOBACK.
       END PROGRAM PB8104K.
