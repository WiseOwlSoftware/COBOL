      *>--- conformance-case
      *> id: pb4305-inspect-converting-to-all-at-85
      *> rules: [1985-SR-VI.6.18.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb4305-inspect-converting-to-all-at-85-control
      *> source-format: fixed
      *>---
      *> kb/Work PB4305 - §1985:VI.6.18.3 SR3: "Each literal must be a
      *> nonnumeric literal and must not be a figurative constant that
      *> begins with the word ALL." The later editions leave literal-5
      *> out of that list (pb4305_inspect_converting_to_all_2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "ABCAB".
       PROCEDURE DIVISION.
       MAIN-P.
<<         INSPECT S CONVERTING "AB" TO ALL "Z".
           DISPLAY S.
           STOP RUN.
