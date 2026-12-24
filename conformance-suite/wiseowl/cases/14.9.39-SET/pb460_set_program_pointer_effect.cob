*>--- conformance-case
*> id: pb460_set_program_pointer_effect
*> rules: [GR-14.9.39.4-17, DOC-A.1-175, DOC-A.1-217, 2002-GR-14.8.35.3-14,
*>    2014-DOC-A.1-156, 2014-DOC-A.1-199, 2014-GR-14.9.35.3-17]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: the test witnesses an implementor-defined effect: "The effect of the SET statement on the program whose
*>   address is being stored in the program-pointer is implementor-defined." (§2002:14.8.35.3 GR14; §2002:B.1 item 140;
*>   §2014:14.9.35.3 GR17; §2023:14.9.39.4 GR17). The three rows are ruled implementor-only (conformance-suite/implementor-only.json).
      *> The witness for the implementor's documented choice of §2002:14.8.35.3 GR14 (an implementor-defined element,
      *> §2002:B.1 item 140 "SET statement (effect of SET on program whose address is being stored in a program-pointer)").
      *> THE DETERMINATION BEING WITNESSED: NONE - storing a program's address neither activates, loads, cancels nor
      *> re-initializes the program. Each address comes from a program-address-identifier, ADDRESS OF PROGRAM literal,
      *> which "creates a unique data item of class pointer and category program-pointer that contains the address of a
      *> program" (§2002:8.4.2.12.3 GR1). PB460SUB counts its own activations in WORKING-STORAGE, which keeps its
      *> last-used state between CALLs of a program that is not INITIAL.
      *>  . CALL "PB460SUB" -> the first activation: COUNT=1.
      *>  . SET PP-1 TO ADDRESS OF PROGRAM "PB460SUB" / SET PP-2 TO PP-1 / SET PP-3 TO ADDRESS OF PROGRAM "PB460SUB" -
      *>    three SETs storing its address; none touches it, so CALL PP-2 -> COUNT=2 (not 1, which a SET that
      *>    re-initialized the program would give).
      *>  . SET PP-4 TO ADDRESS OF PROGRAM "PB460NEVER" names a program never called; the SET does not activate it (it
      *>    would DISPLAY "NEVER-RAN" if it did); PP-4 holds the program's address, so it is not NULL -> PP4-SET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB460PPMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP-1 USAGE PROGRAM-POINTER.
       01 PP-2 USAGE PROGRAM-POINTER.
       01 PP-3 USAGE PROGRAM-POINTER.
       01 PP-4 USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB460SUB"
           SET PP-1 TO ADDRESS OF PROGRAM "PB460SUB"
           SET PP-2 TO PP-1
           SET PP-3 TO ADDRESS OF PROGRAM "PB460SUB"
           SET PP-4 TO ADDRESS OF PROGRAM "PB460NEVER"
           IF PP-4 NOT = NULL DISPLAY "PP4-SET" END-IF
           CALL PP-2
           STOP RUN.
       END PROGRAM PB460PPMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB460SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO WS-COUNT
           DISPLAY "COUNT=" WS-COUNT
           GOBACK.
       END PROGRAM PB460SUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB460NEVER.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NEVER-RAN"
           GOBACK.
       END PROGRAM PB460NEVER.
