using ElementaryBridge.Web.Models;
using Microsoft.EntityFrameworkCore;

namespace ElementaryBridge.Web.Data;

public class ApplicationDbContext : DbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    public DbSet<ToolSlotConfiguration> ToolSlotConfigurations => Set<ToolSlotConfiguration>();
    public DbSet<ToolSlotConfigurationAudit> ToolSlotConfigurationAudits => Set<ToolSlotConfigurationAudit>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<ToolSlotConfiguration>(entity =>
        {
            // Declare the audit trigger so EF Core does not try to use the
            // OUTPUT clause for SaveChanges (which is incompatible with tables
            // that have triggers). See aka.ms/efcore-docs-sqlserver-save-changes-and-output-clause
            entity.ToTable(
                "ToolSlotConfigurations",
                "dbo",
                tb => tb.HasTrigger("trg_ToolSlotConfigurations_Audit"));
            entity.HasKey(e => e.CID);

            entity.Property(e => e.CID).HasColumnName("CID").ValueGeneratedOnAdd();
            entity.Property(e => e.FAMILY).HasColumnName("FAMILY").HasMaxLength(255);
            entity.Property(e => e.MT_CODE).HasColumnName("MT_CODE").HasMaxLength(255);
            entity.Property(e => e.DESTINATION).HasColumnName("DESTINATION").HasMaxLength(255);
            entity.Property(e => e.FCL1).HasColumnName("FCL1").HasMaxLength(255);
            entity.Property(e => e.FCL2).HasColumnName("FCL2").HasMaxLength(255);
            entity.Property(e => e.FCR1).HasColumnName("FCR1").HasMaxLength(255);
            entity.Property(e => e.FFL1).HasColumnName("FFL1").HasMaxLength(255);
            entity.Property(e => e.FFL2).HasColumnName("FFL2").HasMaxLength(255);
            entity.Property(e => e.FFR1).HasColumnName("FFR1").HasMaxLength(255);
            entity.Property(e => e.FFR2).HasColumnName("FFR2").HasMaxLength(255);
            entity.Property(e => e.FFR3).HasColumnName("FFR3").HasMaxLength(255);
            entity.Property(e => e.FFR4).HasColumnName("FFR4").HasMaxLength(255);
            entity.Property(e => e.RCL1).HasColumnName("RCL1").HasMaxLength(255);
            entity.Property(e => e.RCR1).HasColumnName("RCR1").HasMaxLength(255);
            entity.Property(e => e.RCR2).HasColumnName("RCR2").HasMaxLength(255);
            entity.Property(e => e.RFL1).HasColumnName("RFL1").HasMaxLength(255);
            entity.Property(e => e.RFR1).HasColumnName("RFR1").HasMaxLength(255);
            entity.Property(e => e.RFR2).HasColumnName("RFR2").HasMaxLength(255);
            entity.Property(e => e.IsActive).HasColumnName("IsActive");
        });

        modelBuilder.Entity<ToolSlotConfigurationAudit>(entity =>
        {
            entity.ToTable("ToolSlotConfigurationAudits", "dbo");
            entity.HasKey(e => e.AuditId);

            entity.Property(e => e.AuditId).HasColumnName("AuditId").ValueGeneratedOnAdd();
            entity.Property(e => e.ToolSlotConfigurationId).HasColumnName("ToolSlotConfigurationId");
            entity.Property(e => e.AuditAction).HasColumnName("AuditAction").HasMaxLength(10);
            entity.Property(e => e.FieldName).HasColumnName("FieldName").HasMaxLength(128);
            entity.Property(e => e.OldValue).HasColumnName("OldValue");
            entity.Property(e => e.NewValue).HasColumnName("NewValue");
            entity.Property(e => e.ChangedOnUtc).HasColumnName("ChangedOnUtc");
            entity.Property(e => e.ChangedBy).HasColumnName("ChangedBy").HasMaxLength(256);
        });
    }
}
