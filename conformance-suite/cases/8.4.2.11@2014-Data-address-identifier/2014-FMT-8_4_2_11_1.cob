      *>--- conformance-case
      *> id: 2014-FMT-8_4_2_11_1
      *> rules: [2014-FMT-8.4.2.11.1, 2002-FMT-8.4.2.11.1,
      *>    FMT-8.4.3.11.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.11.1, the same in §2002:8.4.2.11.1 and
      *> §2023:8.4.3.11.2: the general format ADDRESS OF identifier-1
      *> does not underline the word OF, so it may be left out. P holds
      *> the address of X, and the based item B at that address shows the
      *> content of X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADNOOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 B BASED PIC X(5).
       01 X PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           SET P TO ADDRESS X
           SET ADDRESS OF B TO P
           DISPLAY B
           STOP RUN.
