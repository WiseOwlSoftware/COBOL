      *>--- conformance-case
      *> id: suite23_display_parameter_without_a_value
      *> rules: [GR-7.3.12.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.12.4 GR3: "If no value is made available from the
      *> operating environment no transfer shall take place."
      *> The test is compiled with no value made available for its
      *> name. The directive is then legal and does nothing: the
      *> program is translated and runs, and the name is still not
      *> defined, since only a DEFINE directive defines one
      *> (§2023:7.3.11.4 GR4).
      *> How a value is made available, and where a transfer goes, are
      *> the implementor's; a WiseOwl COBOL test shows those.
      *> Fails if the directive is refused for want of a value, if it
      *> defines the name, or if the program shows a transfer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23DPAR.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BEFORE"
       >>DISPLAY PARAMETER S23-NO-SUCH-VALUE
       >>DISPLAY "NOTE" PARAMETER S23-NO-SUCH-VALUE UPON LISTING
       >>IF S23-NO-SUCH-VALUE IS DEFINED
           DISPLAY "DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           DISPLAY "AFTER"
           STOP RUN.
