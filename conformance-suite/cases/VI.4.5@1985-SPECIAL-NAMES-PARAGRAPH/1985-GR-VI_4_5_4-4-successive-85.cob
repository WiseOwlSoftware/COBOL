      *>--- conformance-case
      *> id: 1985-GR-VI_4_5_4-4-successive-85
      *> rules: [1985-GR-VI.4.5.4-4, 1985-GR-VI.4.5.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR4d 1)b): "If the value of the nonnumeric
      *> literal contains multiple characters, each character in the
      *> literal, starting with the leftmost character, is assigned
      *> successive ascending positions in the collating sequence being
      *> specified." GR4d 2): the order of the literals gives the
      *> ascending sequence. GR4d 3): a character that is not specified
      *> has a position greater than any specified one.
      *> Derivation: the literals "ZYX" and "M" give Z, Y, X and M the
      *> first four positions, in that order, and A, which is not
      *> specified, comes after them. ASCII and EBCDIC have A < M < X <
      *> Y < Z, so each answer is the opposite of the native one. A
      *> compiler that takes only the first character of "ZYX" leaves Y
      *> and X unspecified: X is then before Y, and M before X.
      *> §1985:VI.4.5.4 GR8: "If the IN phrase is not specified,
      *> symbolic-character-1 represents the character whose ordinal
      *> position in the native character set is specified by
      *> integer-1." NATIVE-1 is the first native character, which is
      *> not Z in any native set. A compiler that looks 1 up in the
      *> program collating sequence takes Z, the first character of AL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4SUCC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYX" "M"
           SYMBOLIC CHARACTERS NATIVE-1 IS 1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C1 PIC X VALUE "Z".
       01  C2 PIC X VALUE "Y".
       01  C3 PIC X VALUE "X".
       01  C4 PIC X VALUE "M".
       01  C5 PIC X VALUE "A".
       01  C6 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF C1 < C2
               DISPLAY "Z BEFORE Y"
           ELSE
               DISPLAY "Y BEFORE Z".
           IF C2 < C3
               DISPLAY "Y BEFORE X"
           ELSE
               DISPLAY "X BEFORE Y".
           IF C3 < C4
               DISPLAY "X BEFORE M"
           ELSE
               DISPLAY "M BEFORE X".
           IF C4 < C5
               DISPLAY "M BEFORE A"
           ELSE
               DISPLAY "A BEFORE M".
           MOVE NATIVE-1 TO C6.
           IF C6 = "Z"
               DISPLAY "ORDINAL 1 IS Z, THE FIRST OF AL"
           ELSE
               DISPLAY "ORDINAL 1 IS NOT Z".
           STOP RUN.
