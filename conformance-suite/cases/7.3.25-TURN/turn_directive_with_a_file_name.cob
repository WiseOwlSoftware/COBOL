      *>--- conformance-case
      *> id: turn_directive_with_a_file_name
      *> rules: [SR-7.3.25.3-4, 2014-SR-7.3.20.2-5, 2002-SR-7.2.19.2-5,
      *>    SR-7.3.25.3-3, 2014-SR-7.3.20.2-4, 2002-SR-7.2.19.2-4,
      *>    2014-FMT-7.3.20.1, 2002-FMT-7.2.19.1, FMT-7.3.25.2,
      *>    SR-7.3.25.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.3 SR2 to SR4 (§2014:7.3.20.2, §2002:7.2.19.2):
      *> file-names follow an exception-name of input-output, none
      *> twice. That they, or the user-defined exception-name of the
      *> last directive, are used is not verified.
      *> The control of turn-file-name-after-another-exception-name,
      *> turn-file-name-after-the-second-exception-name,
      *> turn-one-file-name-twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNFILE.
       PROCEDURE DIVISION.
       MAIN-P.
       >>TURN EC-I-O F1 F2 CHECKING ON
       >>TURN EC-I-O F1 EC-I-O-AT-END F2 CHECKING ON
       >>TURN EC-USER-NEVER CHECKING ON
           DISPLAY "DONE"
           STOP RUN.
