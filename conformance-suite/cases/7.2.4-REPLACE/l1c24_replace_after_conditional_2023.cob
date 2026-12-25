      *>--- conformance-case
      *> id: l1c24_replace_after_conditional_2023
      *> rules: [GR-7.2.1-p6, GR-7.2.1-p11, GR-7.2.4.4-1, GR-7.2.1-p5]
      *> accept: {from: 2023}
      *> files: [l1c24ca.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.1 step 3 and 7.2.4.4 GR1: the REPLACE actions are
      *> applied to the conditionally-processed compilation group,
      *> after IF selection and COPY REPLACING, and the expanded lines
      *> of step 1 are what they read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24I3.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==TAGA== BY =="BASE-REPLACE-KEPT"==.
       >>IF L1C24NONE IS DEFINED
           REPLACE ==TAGA== BY =="FALSE-PATH-REPLACE"==.
       >>END-IF
           DISPLAY TAGA.
       >>IF L1C24NONE IS DEFINED
           DISPLAY "FALSE-PATH-TEXT".
       >>ELSE
           REPLACE ==TAGB== BY =="TRUE-PATH-REPLACE"==
                   ==CPWORD== BY =="COPY-TEXT-REPLACED"==
                   ==MIDWORD== BY =="AFTER-COPY-REPLACING"==.
       >>END-IF
           DISPLAY TAGB.
           COPY l1c24ca.
           COPY l1c24ca REPLACING ==CPWORD== BY ==MIDWORD==.
           STOP RUN.
