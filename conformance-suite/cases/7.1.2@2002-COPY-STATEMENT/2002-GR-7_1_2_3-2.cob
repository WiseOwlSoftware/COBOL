      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-2
      *> rules: [2002-GR-7.1.2.3-2, 2002-FMT-7.1.2.1, 2014-FMT-7.2.2.1,
      *>    GR-7.2.3.4-2, GR-8.3.2.3.1-p2]
      *> accept: {from: 2002}
      *> libraries: {MYLIB: [GREET.cpy]}
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.3 GR2 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Its named COBOL
      *> libraries are declared in `libraries`, each a folder of its
      *> texts beside the test, as every adapter makes a library
      *> available (design section 3.1). UNDECIDED: the confirmation
      *> pass asked whether the text decides the outcome: Under the 2002
      *> text, which resource does library-name MYLIB name, and does a
      *> file 'MYLIB/GREET.cpy' provide the library text GREET OF MYLIB,
      *> or is that mapping implementor-defined? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYLIB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG PIC X(10) VALUE "MAIN TEXT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY GREET OF MYLIB.
           DISPLAY WS-MSG
           STOP RUN.
