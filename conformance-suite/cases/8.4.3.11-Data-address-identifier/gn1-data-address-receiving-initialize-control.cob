      *>--- conformance-case
      *> id: gn1-data-address-receiving-initialize-control
      *> rules: [SR-8.4.3.11.3-5, 2002-SR-8.4.2.11.2-5,
      *>    2014-SR-8.4.2.11.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> gn1-data-address-receiving-initialize:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GN1AB2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 V PIC X(4) VALUE "ABCD".
       01 W PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN.
           SET P TO ADDRESS OF V
           SET ADDRESS OF W TO P
           CONTINUE
           DISPLAY W
           GOBACK.
