      *>--- conformance-case
      *> id: external-file-described-by-the-outer-program-only
      *> rules: [SR-13.18.27.3-3, 2014-SR-13.18.27.2-3,
      *>    2002-SR-13.16.25.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: external_file_of_two_programs_without_global
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR3: "If the GLOBAL clause is not specified
      *> in the file description entry of a containing program, the
      *> file shall not be referenced directly or indirectly by any
      *> input-output statements in any contained program, unless they
      *> are defined as external files in each of the source elements
      *> in which they are referenced."
      *> The containing program describes XF as an external file and
      *> the contained one, which closes it, does not describe it at
      *> all. The exemption asks for the description in each of the
      *> two. §2014:13.18.27.2 SR3 and §2002:13.16.25.2 SR3 have no
      *> exemption and refuse the program too. A compiler that is
      *> satisfied by the EXTERNAL clause of the containing program
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTONLY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "extonly.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT XF.
           CALL "EXTONLYI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTONLYI.
       PROCEDURE DIVISION.
       INNER-P.
<<         CLOSE XF.
           EXIT PROGRAM.
       END PROGRAM EXTONLYI.
       END PROGRAM EXTONLY.
