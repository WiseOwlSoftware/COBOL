      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-4
      *> rules: [2002-SR-14.8.4.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR4: "If the BY REFERENCE phrase is not
      *> specified or implied for an identifier-2 or if identifier-2
      *> is an address-identifier, identifier-2 is a sending
      *> operand." ADDRESS OF A is written with BY CONTENT, with BY
      *> REFERENCE and with no phrase. An address-identifier has no
      *> storage a program can receive into: the called program
      *> reaches A through it and sets its formal parameter to NULL,
      *> and each time the next CALL still passes the address of A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDRARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "ADDRARGS" USING BY CONTENT ADDRESS OF A
           DISPLAY "A IS " A
           MOVE "BBBB" TO A
           CALL "ADDRARGS" USING BY REFERENCE ADDRESS OF A
           DISPLAY "A IS " A
           MOVE "CCCC" TO A
           CALL "ADDRARGS" USING ADDRESS OF A
           DISPLAY "A IS " A
           STOP RUN.
       END PROGRAM ADDRARG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDRARGS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       01 LX PIC X(4) BASED.
       PROCEDURE DIVISION USING LP.
       SUB-P.
           SET ADDRESS OF LX TO LP
           DISPLAY "FORMAL " LX
           MOVE "ZZZZ" TO LX
           SET LP TO NULL
           EXIT PROGRAM.
       END PROGRAM ADDRARGS.
