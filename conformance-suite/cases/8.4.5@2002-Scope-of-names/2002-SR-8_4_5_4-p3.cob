      *>--- conformance-case
      *> id: 2002-SR-8_4_5_4-p3
      *> rules: [2002-SR-8.4.5.4-p3, 2014-SR-8.4.5.4-p3, SR-8.4.6.5-p3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_5_4-p3-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.4 p3: "The methods declared in an interface
      *> definition shall have unique method-names within that
      *> interface definition"; §2014:8.4.5.4 p3 and §2023:8.4.6.5 p3
      *> ask for unique method resolution signatures.
      *> The interface declares the method MTH1, and the marked line
      *> declares MTH1 again. Neither has a parameter, so they have
      *> one name and one signature.
      *> Fails if a compiler takes the two prototypes for one without
      *> a word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02C455.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM S02C455.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MTH1. PROCEDURE DIVISION. END METHOD MTH1.
<<     METHOD-ID. MTH1. PROCEDURE DIVISION. END METHOD MTH1.
       END INTERFACE IFACE1.
