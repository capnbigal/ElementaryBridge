using ElementaryBridge.Web.Data;
using ElementaryBridge.Web.Models;
using Microsoft.EntityFrameworkCore;

namespace ElementaryBridge.Web.Services;

public class ToolSlotConfigurationAuditService : IToolSlotConfigurationAuditService
{
    private readonly IDbContextFactory<ApplicationDbContext> _dbContextFactory;

    public ToolSlotConfigurationAuditService(IDbContextFactory<ApplicationDbContext> dbContextFactory)
    {
        _dbContextFactory = dbContextFactory;
    }

    public async Task<IReadOnlyList<ToolSlotConfigurationAudit>> GetAllAsync(CancellationToken cancellationToken = default)
    {
        await using var db = await _dbContextFactory.CreateDbContextAsync(cancellationToken);

        return await db.ToolSlotConfigurationAudits
            .AsNoTracking()
            .OrderByDescending(x => x.ChangedOnUtc)
            .ThenByDescending(x => x.AuditId)
            .ToListAsync(cancellationToken);
    }
}
