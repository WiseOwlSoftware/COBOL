      *>--- conformance-case
      *> id: pb1668_evaluate_truth_word_pairs
      *> rules: [1985-FMT-VI.6.13.2, 1985-SR-VI.6.13.3-6,
      *>    2002-SR-14.8.12.2-7]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB1668. §1985:VI.6.13.3 SR6 b: "Condition-1,
      *> condition-2, or the words TRUE or FALSE appearing as a
      *> selection object must correspond to a conditional expression
      *> or the words TRUE or FALSE in the set of selection subjects."
      *> §2002:14.8.12.2 SR7 b is the same rule.
      *> §1985:VI.6.13.4 GR1 e: "The truth value 'true' is assigned to
      *> those items specified with the word TRUE, and the truth value
      *> 'false' is assigned to those items specified with the word
      *> FALSE", as a selection subject and as a selection object. Two
      *> equal truth values satisfy the comparison (GR2 a).
      *> TRUE and FALSE each stand right after WHEN and after ALSO, as
      *> the first subject, and FALSE as the subject after ALSO.
      *> Fails if a word object is refused against a word subject, if
      *> it is refused right after WHEN, or if the subject ALSO FALSE
      *> is taken for true (A-TT).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1668EVT.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE TRUE
              WHEN TRUE DISPLAY "T-T"
              WHEN OTHER DISPLAY "T-O"
           END-EVALUATE
           EVALUATE TRUE
              WHEN FALSE DISPLAY "TF-F"
              WHEN OTHER DISPLAY "TF-O"
           END-EVALUATE
           EVALUATE FALSE
              WHEN TRUE DISPLAY "FT-T"
              WHEN FALSE DISPLAY "FT-F"
           END-EVALUATE
           EVALUATE FALSE
              WHEN FALSE DISPLAY "FF-F"
              WHEN OTHER DISPLAY "FF-O"
           END-EVALUATE
           EVALUATE TRUE ALSO FALSE
              WHEN TRUE ALSO TRUE DISPLAY "A-TT"
              WHEN FALSE ALSO FALSE DISPLAY "A-FF"
              WHEN TRUE ALSO FALSE DISPLAY "A-TF"
              WHEN OTHER DISPLAY "A-O"
           END-EVALUATE
           STOP RUN.
