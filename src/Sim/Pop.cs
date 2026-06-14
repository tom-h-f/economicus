using System.Collections.Generic;

namespace Economicus.Sim;

public sealed class Pop
{
    public required string Name { get; init; }
    public double Size { get; set; }
    public double Money { get; set; }

    /// <summary>Per-capita demand per tick, keyed by good id.</summary>
    public Dictionary<string, double> NeedsPerCapita { get; init; } = new();

    /// <summary>Per-capita income added each tick.</summary>
    public double WagePerCapita { get; set; }
}
