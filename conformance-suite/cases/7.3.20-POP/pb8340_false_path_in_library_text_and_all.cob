      *>--- conformance-case
      *> id: pb8340_false_path_in_library_text_and_all
      *> rules: [GR-7.3.20.4-1, GR-7.3.20.4-3, GR-7.3.22.4-2]
      *> accept: {from: 2023}
      *> files: [PB8340P.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.1 step 1: "SOURCE FORMAT directives in the false path shall
      *> be processed to correctly interpret input lines."
      *> The false path of library text saves fixed form for the POP after the
      *> COPY statement (§2023:7.3.4 GR3, one stack). A PUSH ALL in a false path
      *> saves the SOURCE FORMAT directive alone: §2023:7.3.16.4 GR3 omits its
      *> line from the resultant text, where the DEFINE directive is processed
      *> (§2023:7.2.1 step 2), so the POP ALL restores fixed form and leaves the
      *> compilation variable 2.
      *> Fails if the PUSH in a false path saves nothing for the POP
      *> (the text is read in free form), or the POP ALL restores the
      *> DEFINE too (VV IS NOT 2).
       >>DEFINE VV AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8340B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB8340P.
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE 1".
>>POP SOURCE
      * A comment line of fixed form.
000100     DISPLAY "FIXED 1"
       >>IF 1 = 2
       >>PUSH ALL
       >>END-IF
       >>DEFINE VV AS 2 OVERRIDE
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE 2".
>>POP ALL
      * A comment line of fixed form.
       >>IF VV = 2
000200     DISPLAY "VV IS 2"
       >>ELSE
           DISPLAY "VV IS NOT 2"
       >>END-IF
           STOP RUN.
