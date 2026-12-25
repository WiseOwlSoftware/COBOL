      *>--- conformance-case
      *> id: cd-io-without-record
      *> rules: [2002-SR-A.1.2.2-4, 1985-SR-XIV.2.2.3-4]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: cd-io-record-required-refusal-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR4: "If neither option for specifying the
      *> interface area is used, a level 01 data description entry
      *> shall follow the CD entry." The marked entry uses neither and
      *> none follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDQT.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD CIO FOR I-O.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
