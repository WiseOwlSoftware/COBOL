---
cells: ["`call-static`", "`CALL STATIC literal`: the word STATIC says that the program is linked with this one", "Micro Focus and GnuCOBOL", "flagged", "`CALL literal`"]
---
**STATIC changes nothing.** The other compilers choose with it between a program the linker binds and one that is loaded when the CALL runs. Here a CALL finds its program in the run unit first and then as a module
beside the program, whichever word stands there. The word is not reserved: `CALL STATIC` with a data item of that name calls the program the item names, because only a literal follows the vendor word.
