using CampusConnect.API.DTOs.Insights;
using CampusConnect.API.Interfaces;
using ClosedXML.Excel;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;

namespace CampusConnect.API.Services;

public sealed class ReportExportService(IInsightsSpRepository insightsRepository) : IReportExportService
{
    public async Task<(byte[] Content, string ContentType, string FileName)> ExportPlacementsAsync(
        string format,
        CancellationToken cancellationToken = default)
    {
        var bundle = await insightsRepository.GetPlacementExportBundleAsync(cancellationToken);
        var stamp = DateTime.UtcNow.ToString("yyyyMMdd-HHmm");

        if (string.Equals(format, "pdf", StringComparison.OrdinalIgnoreCase))
        {
            var pdfBytes = BuildPdfReport(bundle);
            return (pdfBytes, "application/pdf", $"CampusConnect-Placements-{stamp}.pdf");
        }

        var excelBytes = BuildExcelReport(bundle);
        return (
            excelBytes,
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
            $"CampusConnect-Placements-{stamp}.xlsx");
    }

    private static byte[] BuildExcelReport(PlacementExportBundleDto bundle)
    {
        using var workbook = new XLWorkbook();

        var summarySheet = workbook.Worksheets.Add("Summary");
        summarySheet.Cell(1, 1).Value = "CampusConnect Placement Summary Report";
        summarySheet.Cell(1, 1).Style.Font.Bold = true;
        summarySheet.Cell(1, 1).Style.Font.FontSize = 14;

        var metrics = new (string Label, object Value)[]
        {
            ("Total Students", bundle.Summary.TotalStudents),
            ("Registered Companies", bundle.Summary.RegisteredCompanies),
            ("Active Job Postings", bundle.Summary.ActiveJobPostings),
            ("Total Applications", bundle.Summary.TotalApplications),
            ("Placed Students", bundle.Summary.TotalPlacedStudents),
            ("Unplaced Students", bundle.Summary.UnplacedStudents),
            ("Placement Percentage (%)", bundle.Summary.PlacementPercentage)
        };

        for (var i = 0; i < metrics.Length; i++)
        {
            summarySheet.Cell(i + 3, 1).Value = metrics[i].Label;
            summarySheet.Cell(i + 3, 1).Style.Font.Bold = true;
            summarySheet.Cell(i + 3, 2).Value = XLCellValue.FromObject(metrics[i].Value);
        }
        summarySheet.Columns().AdjustToContents();

        var deptSheet = workbook.Worksheets.Add("Department Wise");
        var deptHeaders = new[] { "Code", "Department", "Total Students", "Placed Students", "Average Package", "Highest Package" };
        for (var c = 0; c < deptHeaders.Length; c++)
        {
            deptSheet.Cell(1, c + 1).Value = deptHeaders[c];
            deptSheet.Cell(1, c + 1).Style.Font.Bold = true;
        }
        for (var r = 0; r < bundle.Departments.Count; r++)
        {
            var d = bundle.Departments[r];
            deptSheet.Cell(r + 2, 1).Value = d.DepartmentCode;
            deptSheet.Cell(r + 2, 2).Value = d.DepartmentName;
            deptSheet.Cell(r + 2, 3).Value = d.TotalStudents;
            deptSheet.Cell(r + 2, 4).Value = d.PlacedStudents;
            deptSheet.Cell(r + 2, 5).Value = d.AveragePackage;
            deptSheet.Cell(r + 2, 6).Value = d.HighestPackage;
        }
        deptSheet.Columns().AdjustToContents();

        var placementsSheet = workbook.Worksheets.Add("Placement Records");
        var placeHeaders = new[] { "Student", "Email", "Department", "Course", "Batch", "Company", "Role", "Package", "Currency", "Offer Date", "Status" };
        for (var c = 0; c < placeHeaders.Length; c++)
        {
            placementsSheet.Cell(1, c + 1).Value = placeHeaders[c];
            placementsSheet.Cell(1, c + 1).Style.Font.Bold = true;
        }
        for (var r = 0; r < bundle.Placements.Count; r++)
        {
            var p = bundle.Placements[r];
            placementsSheet.Cell(r + 2, 1).Value = p.StudentName;
            placementsSheet.Cell(r + 2, 2).Value = p.StudentEmail;
            placementsSheet.Cell(r + 2, 3).Value = p.DepartmentName;
            placementsSheet.Cell(r + 2, 4).Value = p.CourseName;
            placementsSheet.Cell(r + 2, 5).Value = p.GraduationYear;
            placementsSheet.Cell(r + 2, 6).Value = p.CompanyName;
            placementsSheet.Cell(r + 2, 7).Value = p.JobTitle;
            placementsSheet.Cell(r + 2, 8).Value = p.PackageOffered ?? 0m;
            placementsSheet.Cell(r + 2, 9).Value = p.Currency;
            placementsSheet.Cell(r + 2, 10).Value = p.OfferDate.ToString("yyyy-MM-dd");
            placementsSheet.Cell(r + 2, 11).Value = p.OfferStatus;
        }
        placementsSheet.Columns().AdjustToContents();

        using var stream = new MemoryStream();
        workbook.SaveAs(stream);
        return stream.ToArray();
    }

    private static byte[] BuildPdfReport(PlacementExportBundleDto bundle)
    {
        return Document.Create(container =>
        {
            container.Page(page =>
            {
                page.Size(PageSizes.A4);
                page.Margin(30);
                page.DefaultTextStyle(x => x.FontSize(10));

                page.Header().Column(col =>
                {
                    col.Item().Text("CampusConnect – Placement Report").FontSize(18).Bold().FontColor("#0F294A");
                    col.Item().Text($"Generated UTC: {DateTime.UtcNow:yyyy-MM-dd HH:mm} · SK Creative Corner")
                        .FontSize(9).FontColor(Colors.Grey.Darken1);
                });

                page.Content().PaddingVertical(12).Column(col =>
                {
                    col.Spacing(14);

                    col.Item().Text("Executive Summary").FontSize(13).Bold().FontColor("#0F294A");
                    col.Item().Table(t =>
                    {
                        t.ColumnsDefinition(c =>
                        {
                            c.RelativeColumn();
                            c.RelativeColumn();
                            c.RelativeColumn();
                            c.RelativeColumn();
                        });
                        t.Cell().Padding(4).Text($"Students: {bundle.Summary.TotalStudents}").Bold();
                        t.Cell().Padding(4).Text($"Placed: {bundle.Summary.TotalPlacedStudents}").Bold();
                        t.Cell().Padding(4).Text($"Companies: {bundle.Summary.RegisteredCompanies}").Bold();
                        t.Cell().Padding(4).Text($"Rate: {bundle.Summary.PlacementPercentage}%").Bold();
                    });

                    col.Item().Text("Department-Wise Placements").FontSize(13).Bold().FontColor("#0F294A");
                    col.Item().Table(table =>
                    {
                        table.ColumnsDefinition(c =>
                        {
                            c.RelativeColumn(3);
                            c.RelativeColumn(1);
                            c.RelativeColumn(1);
                            c.RelativeColumn(2);
                        });
                        table.Header(h =>
                        {
                            h.Cell().Background("#0F294A").Padding(5).Text("Department").FontColor(Colors.White).Bold();
                            h.Cell().Background("#0F294A").Padding(5).Text("Students").FontColor(Colors.White).Bold();
                            h.Cell().Background("#0F294A").Padding(5).Text("Placed").FontColor(Colors.White).Bold();
                            h.Cell().Background("#0F294A").Padding(5).Text("Avg Package").FontColor(Colors.White).Bold();
                        });
                        foreach (var d in bundle.Departments)
                        {
                            table.Cell().BorderBottom(1).BorderColor(Colors.Grey.Lighten2).Padding(4).Text(d.DepartmentName);
                            table.Cell().BorderBottom(1).BorderColor(Colors.Grey.Lighten2).Padding(4).Text(d.TotalStudents.ToString());
                            table.Cell().BorderBottom(1).BorderColor(Colors.Grey.Lighten2).Padding(4).Text(d.PlacedStudents.ToString());
                            table.Cell().BorderBottom(1).BorderColor(Colors.Grey.Lighten2).Padding(4).Text(d.AveragePackage.ToString("N0"));
                        }
                    });

                    col.Item().Text("Confirmed Placement Records").FontSize(13).Bold().FontColor("#0F294A");
                    col.Item().Table(table =>
                    {
                        table.ColumnsDefinition(c =>
                        {
                            c.RelativeColumn(2);
                            c.RelativeColumn(2);
                            c.RelativeColumn(2);
                            c.RelativeColumn(1.5f);
                        });
                        table.Header(h =>
                        {
                            h.Cell().Background("#0F294A").Padding(5).Text("Student").FontColor(Colors.White).Bold();
                            h.Cell().Background("#0F294A").Padding(5).Text("Company").FontColor(Colors.White).Bold();
                            h.Cell().Background("#0F294A").Padding(5).Text("Role").FontColor(Colors.White).Bold();
                            h.Cell().Background("#0F294A").Padding(5).Text("Package").FontColor(Colors.White).Bold();
                        });
                        foreach (var p in bundle.Placements)
                        {
                            table.Cell().BorderBottom(1).BorderColor(Colors.Grey.Lighten2).Padding(4).Text(p.StudentName);
                            table.Cell().BorderBottom(1).BorderColor(Colors.Grey.Lighten2).Padding(4).Text(p.CompanyName);
                            table.Cell().BorderBottom(1).BorderColor(Colors.Grey.Lighten2).Padding(4).Text(p.JobTitle);
                            table.Cell().BorderBottom(1).BorderColor(Colors.Grey.Lighten2).Padding(4).Text(
                                p.PackageOffered.HasValue ? $"{p.Currency} {p.PackageOffered.Value:N0}" : "—");
                        }
                    });
                });

                page.Footer().AlignCenter().Text(x =>
                {
                    x.Span("Page ");
                    x.CurrentPageNumber();
                    x.Span(" of ");
                    x.TotalPages();
                });
            });
        }).GeneratePdf();
    }
}
