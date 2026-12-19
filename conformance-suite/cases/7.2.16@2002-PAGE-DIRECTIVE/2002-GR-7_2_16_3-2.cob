      *>--- conformance-case
      *> id: 2002-GR-7_2_16_3-2
      *> rules: [2002-GR-7.2.16.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.16.3 GR2 (PAGE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: "If a source listing is being produced, a
      *> PAGE directive shall cause page ejection"; GR3: otherwise "no
      *> effect". Run-time output is never affected; what the text
      *> leaves to the implementor, which this test does not show: "If a
      *> source listing is being produced": the 2002 text leaves to the
      *> implementation whether a listing exists and its form. Page
      *> ejection shows only there, so a program can show only that
      *> >>PAGE is accepted. The test also DISPLAYs unedited numerics X,
      *> Y; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGEDIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       >>PAGE
       01 Y PIC 9 VALUE 5.
       01 EX PIC Z.
       01 EY PIC Z.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE PAGE"
       >>PAGE
           ADD 1 TO X
           MOVE X TO EX
           MOVE Y TO EY
           DISPLAY "AFTER PAGE " EX EY
           STOP RUN.
