using ElementaryBridge.Web.Data;
using ElementaryBridge.Web.Models;
using Microsoft.EntityFrameworkCore;

namespace ElementaryBridge.Web.Services;

public class ToolSlotConfigurationService : IToolSlotConfigurationService
{
    private readonly IDbContextFactory<ApplicationDbContext> _dbContextFactory;

    public ToolSlotConfigurationService(IDbContextFactory<ApplicationDbContext> dbContextFactory)
    {
        _dbContextFactory = dbContextFactory;
    }

    public async Task<IReadOnlyList<ToolSlotConfiguration>> GetAllAsync(CancellationToken cancellationToken = default)
    {
        await using var db = await _dbContextFactory.CreateDbContextAsync(cancellationToken);

        return await db.ToolSlotConfigurations
            .AsNoTracking()
            .OrderBy(x => x.CID)
            .ToListAsync(cancellationToken);
    }

    public async Task UpdateAsync(ToolSlotConfiguration item, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(item);

        await using var db = await _dbContextFactory.CreateDbContextAsync(cancellationToken);

        // The item came from a different (no-tracking) context. Update() attaches it
        // and marks every property as Modified, so SaveChangesAsync issues a single
        // UPDATE for the row. The audit trigger on dbo.ToolSlotConfigurations will
        // record only the columns that actually changed.
        db.ToolSlotConfigurations.Update(item);
        await db.SaveChangesAsync(cancellationToken);
    }

    public async Task AddAsync(ToolSlotConfiguration item, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(item);

        await using var db = await _dbContextFactory.CreateDbContextAsync(cancellationToken);

        db.ToolSlotConfigurations.Add(item);
        await db.SaveChangesAsync(cancellationToken);
        // EF populates item.CID with the new IDENTITY value after SaveChangesAsync.
    }
}
