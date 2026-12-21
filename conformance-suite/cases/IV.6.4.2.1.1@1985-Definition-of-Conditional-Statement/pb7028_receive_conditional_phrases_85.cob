      *>--- conformance-case
      *> id: pb7028_receive_conditional_phrases_85
      *> rules: [1985-GR-IV.6.4.2.1.1-6, 1985-GR-IV.6.4.2.1.1.1-5,
      *>    1985-SR-IV.4.2.2.1.1-L2.2]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.6.4.2.1.1 GR6 (cite.py: OK): "A
      *> RECEIVE statement that specifies a NO DATA or WITH DATA
      *> phrase." is a conditional statement, and §1985:IV.6.4.2.1.1.1 GR5 (cite.py: OK) "NO DATA or WITH DATA phrase when
      *> specified within a RECEIVE statement." is a conditional
      *> phrase. The communication description entry names its CD with
      *> a cd-name, one of the user-defined word sets of
      *> §1985:IV.4.2.2.1.1 (cite.py: OK).
      *> The program describes the communication description entry
      *> CD-IN for input in the Communication Section (its level 01
      *> interface area follows, as §1985:XIV.2.2.3 SR4 asks when no
      *> clause names the items) and writes a RECEIVE statement with
      *> both conditional phrases, closed by END-RECEIVE, in a
      *> paragraph that the run never reaches (no message source
      *> exists in the test's environment). The test shows that the
      *> statement is accepted where it stands.
      *> Derivation: the run executes MAIN-PARA only, shows START and
      *> stops at STOP RUN; the paragraph RCV-PARA with the
      *> conditional RECEIVE is not executed, so nothing else is
      *> shown.
      *> How it can fail: a compiler that refuses the Communication
      *> Section, the cd-name or the RECEIVE statement with its NO
      *> DATA and WITH DATA phrases.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028RCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(20).
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-AREA.
           02  CD-QUEUE PIC X(12).
           02  CD-SUBQ-1 PIC X(12).
           02  CD-SUBQ-2 PIC X(12).
           02  CD-SUBQ-3 PIC X(12).
           02  CD-DATE PIC 9(6).
           02  CD-TIME PIC 9(8).
           02  CD-SOURCE PIC X(12).
           02  CD-LENGTH PIC 9(4).
           02  CD-END-KEY PIC X.
           02  CD-STATUS PIC XX.
           02  CD-COUNT PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           STOP RUN.
       RCV-PARA.
           RECEIVE CD-IN MESSAGE INTO MSG
               NO DATA DISPLAY "NODATA"
               WITH DATA DISPLAY "DATA"
           END-RECEIVE.
