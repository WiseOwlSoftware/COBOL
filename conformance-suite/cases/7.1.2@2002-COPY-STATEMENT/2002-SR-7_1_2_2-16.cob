      *>--- conformance-case
      *> id: 2002-SR-7_1_2_2-16
      *> rules: [2002-SR-7.1.2.2-16, GR-7.2.3.4-9]
      *> accept: {from: 2002}
      *> files: [LIBTX16.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR16 (COPY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the confirm record (CONFIRMED) of the
      *> suite-2002 run, its library texts renamed apart from another
      *> test's of the folder by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> PFX-A is the rightmost text-word of the library text, with no
      *> period after it. §2023:7.2.3.4 GR9 g): "The comparison
      *> operation continues until the rightmost text-word in the
      *> library text has either participated in a match or been
      *> considered as a leftmost library text-word". A compiler that
      *> stops before the last text-word shows OLD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYPW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PFX-A PIC X(3) VALUE "OLD".
       01 NEW-A PIC X(3) VALUE "NEW".
       PROCEDURE DIVISION.
           COPY LIBTX16 REPLACING LEADING ==PFX== BY ==NEW==.
           STOP RUN.
