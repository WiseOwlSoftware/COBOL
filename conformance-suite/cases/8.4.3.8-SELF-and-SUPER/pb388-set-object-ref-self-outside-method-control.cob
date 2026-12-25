      *>--- conformance-case
      *> id: pb388-set-object-ref-self-outside-method-control
      *> rules: [SR-8.4.3.8.3-1, 2002-SR-8.4.2.8.2-1,
      *>    2014-SR-8.4.2.8.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb388-set-object-ref-self-outside-method:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB388-SET-OBJ-SELF-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-OBJ TO NULL.
           DISPLAY "OK"
           GOBACK.
