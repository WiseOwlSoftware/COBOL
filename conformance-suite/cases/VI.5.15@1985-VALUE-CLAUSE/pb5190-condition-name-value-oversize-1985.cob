      *>--- conformance-case
      *> id: pb5190-condition-name-value-oversize-1985
      *> rules: [1985-SR-VI.5.15.3-3, SR-13.18.63.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5190_condition_name_value_fits
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.3 SR3: "Nonnumeric literals in a VALUE clause of
      *> an item must not exceed the size indicated by the PICTURE
      *> clause." A condition-name has the PICTURE of its conditional
      *> variable (§1985:VI.5.15.5 GR1), here X, and the literal "cd"
      *> has two characters. From 2002 the same program is legal and
      *> the condition is never true (§2002:13.16.61.2 SR4,
      *> pb598_condition_name_value_size). (kb/Work PB5190.)
      *> Fails if the size of nonnumeric literals is not checked at
      *> level 88.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5190OVR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XV PIC X VALUE "c".
<<         88  XC VALUE "cd".
       PROCEDURE DIVISION.
       P1.
           IF XC DISPLAY "XC TRUE" ELSE DISPLAY "XC FALSE".
           STOP RUN.
