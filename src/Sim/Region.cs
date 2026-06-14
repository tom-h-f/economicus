using System.Collections.Generic;

namespace Economicus.Sim;

public sealed class Region
{
    public required string Name { get; init; }

    public List<Pop> Pops { get; } = new();
    public List<Building> Buildings { get; } = new();
    public Dictionary<string, double> Stock { get; } = new();
    public Market Market { get; } = new();

    public Dictionary<string, List<double>> PriceHistory { get; } = new();
    public Dictionary<string, List<double>> StockHistory { get; } = new();

    public double StockOf(string good) => Stock.TryGetValue(good, out var v) ? v : 0.0;
}
