      *>--- conformance-case
      *> id: expands-too-few-parameters
      *> rules: [GR-12.3.8.4-5, 2014-GR-12.3.7.3-5, 2002-GR-12.2.7.3-5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The rule counts
      *>    the parameters two places of the source text write"}
      *> control: expands-too-few-parameters-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR5: "The number of parameters in the USING
      *> phrase of the EXPANDS phrase of the class-specifier shall be
      *> the same as the number of parameters in the USING clause of
      *> the CLASS-ID paragraph of object-class-name-2."
      *> FEWCPA has two parameters and the specifier gives one. Fails
      *> if only a parameter too many is flagged.
       IDENTIFICATION DIVISION.
       CLASS-ID. FEWCBX.
       END CLASS FEWCBX.
       IDENTIFICATION DIVISION.
       CLASS-ID. FEWCPA USING EL1 EL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EL1
           CLASS EL2.
       END CLASS FEWCPA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEWCMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FEWCBX
           CLASS FEWCPA
<<         CLASS FEWCX EXPANDS FEWCPA USING FEWCBX.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM FEWCMN.
