      *>--- conformance-case
      *> id: switch_condition_name_of_the_off_status_alone_85
      *> rules: [1985-SR-IV.4.2.2.1.1.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.1.1 p2: in the SPECIAL-NAMES paragraph "a
      *> condition-name must be assigned to the on status or off
      *> status, or both, of implementor-defined switches."
      *> SW-DOWN is assigned to the off status, and no condition-name to
      *> the on status. It is true after SET SW TO OFF (T) and false
      *> after SET SW TO ON (F). Fails if the OFF STATUS phrase is
      *> refused without the ON STATUS phrase, or if a condition-name
      *> that stands alone is taken for the on status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWOFFAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW OFF STATUS IS SW-DOWN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW TO OFF.
           IF SW-DOWN DISPLAY "OFF T" ELSE DISPLAY "OFF F".
           SET SW TO ON.
           IF SW-DOWN DISPLAY "ON  T" ELSE DISPLAY "ON  F".
           STOP RUN.
