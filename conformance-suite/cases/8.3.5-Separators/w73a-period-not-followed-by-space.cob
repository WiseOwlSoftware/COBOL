      *>--- conformance-case
      *> id: w73a-period-not-followed-by-space
      *> rules: [SR-8.3.5-3, 2014-SR-8.3.2-3, 2002-SR-8.3.2-3,
      *>    1985-SR-IV.4.2.1-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: w73a-period-not-followed-by-space-control
      *> source-format: fixed
      *>---
      *> kb/Work PB1394. §2023:8.3.5 SR3, §2014:8.3.2 SR3 and
      *> §2002:8.3.2 SR3: "The COBOL character period, when followed by
      *> a space, is a separator." §1985:IV.4.2.1 SR3 says the same of
      *> the punctuation character. The first period of the marked line
      *> has no space after it, so it ends no sentence, and N.DISPLAY
      *> is no word.
      *> Fails if a period ends the sentence whatever follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73APD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X VALUE "5".
       01 M PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY N.DISPLAY M.
           DISPLAY N M.
           STOP RUN.
