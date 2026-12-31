---
cells: ["`device-name-without-special-names`", "`ACCEPT … FROM device-name` and `DISPLAY … UPON device-name` for a device-name that no SPECIAL-NAMES entry gives a mnemonic-name: `CONSOLE`, `SYSIN`, `SYSOUT`, `SYSERR`, `STDIN`, `STDOUT`, `STDERR`, `COMMAND-LINE`, `ARGUMENT-NUMBER`, `ARGUMENT-VALUE`, `ENVIRONMENT-NAME`, `ENVIRONMENT-VALUE`", "IBM Enterprise COBOL, Micro Focus, GnuCOBOL", "flagged", "`SPECIAL-NAMES. device-name IS mnemonic-name.` (§2023:12.3.7.2) and the mnemonic-name in the statement"]
---
**The statement does what it does with a mnemonic-name of that device** (§7 item 189 lists the devices and what each is). The device-names are not reserved: a mnemonic-name of the program's own is what the word means in it, whichever device that
entry names, and any other declaration of the word keeps its meaning too. A word that is neither a mnemonic-name nor a device-name is refused, as is a device that cannot do what the statement asks (COBOL0817).
