// The C# program of the release's proof: it references the package WiseOwl.COBOL.Runtime and a program compiled by the installed cobol.
using System;
using System.Globalization;
using WiseOwl.Cobol.Runtime.Control;

RunUnit.Run(_ =>
{
    decimal total = Cobol.addtax.ADDTAX.Call(100.00m, 0.08m);
    Console.WriteLine(total.ToString("0.00", CultureInfo.InvariantCulture));
});
