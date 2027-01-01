// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The devices that are the process's environment variables and command line (<c>ENVIRONMENT-NAME</c>, <c>ENVIRONMENT-VALUE</c>, <c>COMMAND-LINE</c>,
/// <c>ARGUMENT-NUMBER</c>, <c>ARGUMENT-VALUE</c>, docs/conformance DOC-A.1-189) and the source of <c>ACCEPT … FROM ENVIRONMENT name</c>. One of each run unit
/// (<see cref="RunUnit.HostEnvironment"/>), because two of the devices are positioned: ENVIRONMENT-NAME says which variable ENVIRONMENT-VALUE is, and each
/// ACCEPT FROM ARGUMENT-VALUE reads the argument after the last one. The variables and the arguments themselves are the process's.
/// <para>Every transfer says in <see cref="Found"/> whether there was a value to transfer, which is what the statement's [NOT] ON EXCEPTION phrases ask.</para>
/// </summary>
public sealed class HostEnvironment
{
    /// <summary>The number of digits the count of arguments is accepted as; a count they cannot hold is their highest value.</summary>
    public const int ArgumentCountDigits = 6;

    private const int HighestArgumentCount = 999_999;

    private int _argumentsRead;
    private string? _variable;

    /// <summary>Whether the last transfer found what it asked for: the variable exists, the argument exists, the name can be a variable's.</summary>
    [GeneratedCodeCallable]
    public bool Found { get; private set; } = true;

    // The first element is the program's own name; a host that gives none has no arguments either.
    private static ReadOnlySpan<string> Arguments => Environment.GetCommandLineArgs() is [_, ..] line ? line.AsSpan(1) : [];

    /// <summary>ACCEPT FROM COMMAND-LINE: the arguments, one space between two.</summary>
    [GeneratedCodeCallable]
    public string CommandLine()
    {
        Found = true;
        return string.Join(' ', Arguments);
    }

    /// <summary>ACCEPT FROM ARGUMENT-NUMBER: how many arguments the command line has.</summary>
    [GeneratedCodeCallable]
    public long ArgumentCount()
    {
        Found = true;
        return Math.Min(Arguments.Length, HighestArgumentCount);
    }

    /// <summary>ACCEPT FROM ARGUMENT-VALUE: the argument after the last one read, the first one at the start of the run unit. After the last argument nothing is
    /// found and the position stays.</summary>
    [GeneratedCodeCallable]
    public string ArgumentValue()
    {
        var arguments = Arguments;
        Found = _argumentsRead < arguments.Length;
        return Found ? arguments[_argumentsRead++] : "";
    }

    /// <summary>DISPLAY … UPON ARGUMENT-NUMBER: the argument <paramref name="number"/> is the next one ACCEPT FROM ARGUMENT-VALUE reads. A number that is no
    /// argument's is not found and leaves the position as it is.</summary>
    [GeneratedCodeCallable]
    public void SelectArgument(string number)
    {
        Found = int.TryParse(number.Trim(), NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out int n) && n >= 1 && n <= Arguments.Length;
        if (Found) _argumentsRead = n - 1;
    }

    /// <summary>DISPLAY … UPON ENVIRONMENT-NAME: ENVIRONMENT-VALUE is the variable <paramref name="name"/> from now on.</summary>
    [GeneratedCodeCallable]
    public void NameVariable(string name)
    {
        string variable = Text(name);
        Found = CanName(variable);
        _variable = Found ? variable : null;
    }

    /// <summary>ACCEPT FROM ENVIRONMENT-VALUE: the value of the variable ENVIRONMENT-NAME named. Nothing is found before one is named.</summary>
    [GeneratedCodeCallable]
    public string EnvironmentValue() => _variable is { } name ? ValueOf(name) : NotFound();

    /// <summary>ACCEPT FROM ENVIRONMENT <paramref name="name"/>: the value of that variable. ENVIRONMENT-NAME is as it was.</summary>
    [GeneratedCodeCallable]
    public string VariableNamed(string name) => ValueOf(Text(name));

    /// <summary>DISPLAY … UPON ENVIRONMENT-VALUE: gives the variable ENVIRONMENT-NAME named the value <paramref name="value"/>, for this process and the ones it starts.</summary>
    [GeneratedCodeCallable]
    public void SetVariable(string value) => Give(_variable, Text(value));

    /// <summary>SET ENVIRONMENT <paramref name="name"/> TO <paramref name="value"/>: gives that variable the value, for this process and the ones it starts. ENVIRONMENT-NAME is as
    /// it was, and a name or a value the environment cannot hold changes nothing.</summary>
    [GeneratedCodeCallable]
    public void SetVariableNamed(string name, string value) => Give(CanName(Text(name)) ? Text(name) : null, Text(value));

    private void Give(string? variable, string value)
    {
        Found = variable is not null && !value.Contains('\0');
        if (Found) Environment.SetEnvironmentVariable(variable!, value);
    }

    /// <summary><paramref name="value"/> as a numeric item receives it: a value of no characters is zero.</summary>
    [GeneratedCodeCallable]
    public static string NumberText(string value) => value.Length == 0 ? "0" : value;

    private string ValueOf(string name)
    {
        string? value = CanName(name) ? Environment.GetEnvironmentVariable(name) : null;
        Found = value is not null;
        return value ?? "";
    }

    private string NotFound()
    {
        Found = false;
        return "";
    }

    /// <summary>The characters an item of a fixed size stands for: a name or a value has no trailing spaces.</summary>
    private static string Text(string characters) => characters.TrimEnd(' ');

    private static bool CanName(string name) => name.Length > 0 && !name.Contains('=') && !name.Contains('\0');
}
