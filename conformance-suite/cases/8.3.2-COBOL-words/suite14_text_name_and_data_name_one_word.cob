      *>--- conformance-case
      *> id: suite14_text_name_and_data_name_one_word
      *> rules: [SR-8.3.2.1-4, 2002-SR-8.3.1.1-4, 2014-SR-8.3.1.1-4]
      *> accept: {from: 2002}
      *> files: [GREETING.cpy]
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.1 SR4: "A given word may be used as a system-name
      *> and as a user-defined word"
      *> A text-name is a system-name (§2014:8.3.1.1.2 p2). GREETING
      *> is the text-name of the COPY statement and, in the text it
      *> copies, a data-name.
      *> A computer-name is a system-name too: SUITE-COMPUTER names the
      *> source computer and a data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14TXNAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY GREETING.
       01 SUITE-COMPUTER PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY GREETING
           MOVE "AGAIN" TO GREETING
           DISPLAY GREETING
           DISPLAY SUITE-COMPUTER
           STOP RUN.
