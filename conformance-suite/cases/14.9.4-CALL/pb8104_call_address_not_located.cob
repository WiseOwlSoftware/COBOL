      *>--- conformance-case
      *> id: pb8104_call_address_not_located
      *> rules: [SR-14.9.4.3-1, GR-8.4.3.13.4-4, 2002-GR-8.4.2.12.3-4,
      *>     2014-GR-8.4.2.13.3-4, 2002-SR-14.8.4.2-1,
      *>    2014-SR-14.9.4.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> "If the runtime system cannot locate the program, the
      *> EC-PROGRAM-NOT-FOUND exception condition is set to exist and the
      *> value of the address-identifier is the predefined address NULL"
      *> (2002:8.4.2.12.3 GR4, 2014:8.4.2.13.3 GR4, 2023:8.4.3.13.4 GR4).
      *> A CALL through NULL calls no program and its ON EXCEPTION phrase
      *> takes control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8104L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(8) VALUE "PB8104Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL ADDRESS OF PROGRAM WS-NAME
               ON EXCEPTION DISPLAY "EXCEPTION"
               NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL
           CALL ADDRESS OF PROGRAM "PB8104Y"
               ON EXCEPTION DISPLAY "EXCEPTION"
           END-CALL
           STOP RUN.
