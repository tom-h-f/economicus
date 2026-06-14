using System;
using System.Collections.Generic;

namespace Economicus.Sim;

public sealed class Simulation
{
    public int Tick { get; private set; }
    public Region Region { get; }

    private readonly Random _rng;

    public Simulation(int seed = 1)
    {
        _rng = new Random(seed);
        Region = BuildSliceRegion();
    }

    public void Step()
    {
        var r = Region;
        var supply = NewGoodTotals();
        var demand = NewGoodTotals();

        RunProduction(r, supply);
        RunConsumption(r, demand);

        foreach (var g in Goods.All)
            r.Market.UpdatePrice(g.Id, supply[g.Id], demand[g.Id]);

        RecordHistory(r);
        Tick++;
    }

    private static void RunProduction(Region r, Dictionary<string, double> supply)
    {
        foreach (var b in r.Buildings)
        {
            double frac = 1.0;
            foreach (var (gid, qty) in b.Recipe.Inputs)
            {
                double required = qty * b.Level;
                if (required > 0)
                    frac = Math.Min(frac, r.StockOf(gid) / required);
            }
            frac = Math.Clamp(frac, 0.0, 1.0);
            double runs = b.Level * frac;
            if (runs <= 0) continue;

            foreach (var (gid, qty) in b.Recipe.Inputs)
                r.Stock[gid] = r.StockOf(gid) - qty * runs;

            foreach (var (gid, qty) in b.Recipe.Outputs)
            {
                r.Stock[gid] = r.StockOf(gid) + qty * runs;
                supply[gid] += qty * runs;
            }
        }
    }

    private static void RunConsumption(Region r, Dictionary<string, double> demand)
    {
        foreach (var pop in r.Pops)
        {
            pop.Money += pop.WagePerCapita * pop.Size;

            foreach (var (gid, perCapita) in pop.NeedsPerCapita)
            {
                double want = perCapita * pop.Size;
                demand[gid] += want;

                double price = r.Market.Price[gid];
                double affordable = price > 0 ? pop.Money / price : want;
                double bought = Math.Min(want, Math.Min(r.StockOf(gid), affordable));
                if (bought <= 0) continue;

                r.Stock[gid] = r.StockOf(gid) - bought;
                pop.Money -= bought * price;
            }
        }
    }

    private static void RecordHistory(Region r)
    {
        foreach (var g in Goods.All)
        {
            r.PriceHistory[g.Id].Add(r.Market.Price[g.Id]);
            r.StockHistory[g.Id].Add(r.StockOf(g.Id));
        }
    }

    private static Dictionary<string, double> NewGoodTotals()
    {
        var d = new Dictionary<string, double>();
        foreach (var g in Goods.All) d[g.Id] = 0.0;
        return d;
    }

    private static Region BuildSliceRegion()
    {
        var r = new Region { Name = "Heartland" };

        foreach (var g in Goods.All)
        {
            r.Stock[g.Id] = 0.0;
            r.PriceHistory[g.Id] = new List<double>();
            r.StockHistory[g.Id] = new List<double>();
        }

        r.Market.SetBasePrice(Goods.Grain.Id, 1.0);
        r.Market.SetBasePrice(Goods.Food.Id, 2.0);

        r.Buildings.Add(new Building
        {
            Recipe = new Recipe { Name = "Farm", Outputs = { [Goods.Grain.Id] = 10.0 } },
        });
        r.Buildings.Add(new Building
        {
            Recipe = new Recipe
            {
                Name = "Mill",
                Inputs = { [Goods.Grain.Id] = 8.0 },
                Outputs = { [Goods.Food.Id] = 8.0 },
            },
        });

        r.Pops.Add(new Pop
        {
            Name = "Workers",
            Size = 100.0,
            Money = 1000.0,
            WagePerCapita = 0.2,
            NeedsPerCapita = { [Goods.Food.Id] = 0.1 },
        });

        return r;
    }
}
