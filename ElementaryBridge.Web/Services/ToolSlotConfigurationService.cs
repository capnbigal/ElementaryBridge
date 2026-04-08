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
}
