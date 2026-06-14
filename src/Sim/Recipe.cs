using System.Collections.Generic;

namespace Economicus.Sim;

public sealed class Recipe
{
    public required string Name { get; init; }
    public Dictionary<string, double> Inputs { get; init; } = new();
    public Dictionary<string, double> Outputs { get; init; } = new();
}

public sealed class Building
{
    public required Recipe Recipe { get; init; }

    /// <summary>Throughput multiplier: how many recipe runs per tick at full input availability.</summary>
    public double Level { get; set; } = 1.0;
}
