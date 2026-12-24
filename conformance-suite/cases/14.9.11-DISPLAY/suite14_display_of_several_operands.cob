      *>--- conformance-case
      *> id: suite14_display_of_several_operands
      *> rules: [GR-14.9.11.4-4, GR-14.9.11.4-6, 2002-GR-14.8.10.3-4,
      *>    2002-GR-14.8.10.3-6, 2014-GR-14.9.10.3-4, 2014-GR-14.9.10.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The data of a DISPLAY statement is transferred to the device,
      *> and the values of several operands follow one another with no
      *> change of position between them (§2002:14.8.10.3 GR4 and GR6,
      *> §2014:14.9.10.3 GR4 and GR6, §2023:14.9.11.4 GR4 and GR6).
      *> The size of a data transfer is the implementor's (GR2), so no
      *> line is longer than ten characters. Lines 1 and 2 are the same
      *> characters from one operand and from three.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DSPO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ALL PIC X(10) VALUE "ABCDEFGHIJ".
       01  W-1   PIC X(3)  VALUE "ABC".
       01  W-2   PIC X(5)  VALUE "DEFGH".
       01  W-SP  PIC X(3)  VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-ALL.
           DISPLAY W-1 W-2 "IJ".
           DISPLAY "[" W-SP "]" W-1.
           STOP RUN.
