      *>--- conformance-case
      *> id: expands-too-few-parameters-of-an-interface
      *> rules: [GR-12.3.8.4-8, 2014-GR-12.3.7.3-8, 2002-GR-12.2.7.3-8]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The rule counts
      *>    the parameters two places of the source text write"}
      *> control: expands-too-few-parameters-of-an-interface-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR8: "The number of parameters in the USING
      *> phrase of the EXPANDS phrase of the interface-specifier shall
      *> be the same as the number of parameters in the USING phrase
      *> of the INTERFACE-ID paragraph of interface-name-3."
      *> FEWIPA has two parameters and the specifier gives one. Fails
      *> if only a parameter too many is flagged.
       IDENTIFICATION DIVISION.
       CLASS-ID. FEWIBX.
       END CLASS FEWIBX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FEWIPA USING EL1 EL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EL1
           CLASS EL2.
       END INTERFACE FEWIPA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEWIMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FEWIBX
           INTERFACE FEWIPA
<<         INTERFACE FEWIX EXPANDS FEWIPA USING FEWIBX.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM FEWIMN.
