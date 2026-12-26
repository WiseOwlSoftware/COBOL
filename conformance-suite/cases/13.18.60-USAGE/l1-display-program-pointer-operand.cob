*>--- conformance-case
*> id: l1-display-program-pointer-operand
*> rules: [SR-13.18.60.3-8, SR-14.9.11.3-1, GR-8.5.2.1-T2.9,
*>    2014-SR-13.18.60.2-8, 2014-SR-14.9.10.2-1, 2002-SR-14.8.10.2-1,
*>    2002-GR-8.5.2-T3.8, 2002-SR-13.16.58.2-7, 2014-GR-8.5.2-T3.8]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "A syntax rule of DISPLAY names the class pointer, and the
*>    table of classes puts the category program-pointer in it"}
*> control: l1-display-program-pointer-operand-control
*> source-format: free
*>---
      *> ISO §2023:14.9.11.3 SR1 — "Identifier-1 shall not reference a data item of class message-tag, object,
      *> or pointer."
      *> (cite.py --check 14.9.11.3 "Identifier-1 shall not reference a data item of class message-tag,
      *> object, or pointer." -> OK, §2023:14.9.11.3 rule 1.)
      *>
      *> DERIVED BEFORE MEASURING. §2023:8.4.3.13.4 GR1 makes a program-address-identifier "of class pointer and
      *> category program-pointer", and §2023:13.18.60.4 GR24 makes USAGE PROGRAM-POINTER a program-pointer data
      *> item. Category program-pointer is therefore CLASS POINTER, so SR1 excludes it exactly as it
      *> excludes USAGE POINTER — this is the category a fix that special-cased "USAGE POINTER" would have
      *> left printing a CLR carrier (feedback_model_the_rule_shape_not_one_case). REJECTED at 2002+
      *> (usage-program-pointer-2002; at 85 the usage gate rejects the data entry under its own rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PP USAGE PROGRAM-POINTER.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY WS-PP *> <<
           STOP RUN.
