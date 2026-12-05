import 'package:flutter/material.dart';
import '../../../../../core/theme/nez_colors.dart';
import '../../../../../core/theme/nez_typography.dart';
import '../../../data/daily_widget_models.dart';
import '../widget_detail_modal.dart';

class JobAlertsWidget extends StatelessWidget {
  final DashboardWidget widgetData;
  final Map<String, dynamic>? widgetsContent;
  final VoidCallback? onDelete;

  const JobAlertsWidget({
    super.key,
    required this.widgetData,
    this.widgetsContent,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (widgetData.type.name == 'internships') {
      final intData = widgetsContent?['internships'] as Map<String, dynamic>?;
      final rawInternships = intData?['internships'] as List<dynamic>?;
      final internships = (rawInternships != null && rawInternships.isNotEmpty)
          ? rawInternships.take(3).toList()
          : [
              {"role": "Frontend Dev Intern", "company": "Swiggy", "stipend": "₹35,000/mo", "duration": "6 Months"},
              {"role": "Product Design Intern", "company": "Cred", "stipend": "₹30,000/mo", "duration": "3 Months"},
            ];
      
      return Container(
        margin: EdgeInsets.only(bottom: 14),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.strokeLight, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.badge_rounded, size: 18, color: Colors.blue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'INTERNSHIPS & OPPORTUNITIES',
                          style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null) GestureDetector(onTap: onDelete, child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted)),
              ],
            ),
            SizedBox(height: 12),
            if (internships.isEmpty) Text('Loading internships...', style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 13))
            else Column(
              children: internships.map((i) {
                final intern = i as Map<String, dynamic>;
                return Padding(
                  padding: EdgeInsets.only(bottom: i == internships.last ? 0 : 8.0),
                  child: InkWell(
                    onTap: () {
                      WidgetDetailModal.show(
                        context: context,
                        title: intern['role'] ?? 'Internship Opportunity',
                        category: 'Internship Opportunity',
                        icon: Icons.badge_rounded,
                        iconColor: Colors.blue,
                        subtitle: '${intern['company']} • ${intern['duration']}',
                        body: 'Official internship opening at ${intern['company']} for ${intern['role']}. Paid stipend of ${intern['stipend']}. Apply before spots fill up!',
                        keyValues: {
                          "Company": intern['company'] ?? '--',
                          "Stipend": intern['stipend'] ?? '--',
                          "Duration": intern['duration'] ?? '--',
                        },
                        actionUrl: intern['url'] ?? 'https://jobicy.com',
                        actionLabel: 'Apply Now',
                      );

                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(color: context.colors.canvas, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(intern['role'] ?? '--', style: NezTextStyle.displayLarge(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                                Text('${intern['company']} • ${intern['duration']}', style: NezTextStyle.bodySmall(fontSize: 11, color: context.colors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                            child: Text(intern['stipend'] ?? '--', style: NezTextStyle.bodySmall(fontSize: 11, color: Colors.blue).copyWith(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    }

    // Default Job Alerts
    final jobsData = widgetsContent?['jobs'] as Map<String, dynamic>?;
    final rawJobs = jobsData?['jobs'] as List<dynamic>?;
    final jobs = (rawJobs != null && rawJobs.isNotEmpty)
        ? rawJobs.take(3).toList()
        : [
            {"role": "Senior Flutter Developer", "company": "Razorpay", "location": "Bengaluru (Hybrid)", "salary": "₹24 - 36 LPA"},
            {"role": "Backend Engineer (FastAPI)", "company": "Groww", "location": "Bengaluru (On-site)", "salary": "₹22 - 32 LPA"},
          ];

    return Container(
      margin: EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.strokeLight, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.work_outline_rounded, size: 18, color: context.colors.coral),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'JOBS & HIRING ALERTS',
                        style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted),
                ),
            ],
          ),
          SizedBox(height: 12),
          if (jobs.isEmpty)
            Text('Loading job alerts...', style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 13))
          else
            Column(
              children: jobs.map((j) {
                final job = j as Map<String, dynamic>;
                return Padding(
                  padding: EdgeInsets.only(bottom: j == jobs.last ? 0 : 8.0),
                  child: _JobRow(
                    role: job['role'] ?? '--',
                    company: job['company'] ?? '--',
                    location: job['location'] ?? '--',
                    stipend: job['salary'] ?? '--',
                    url: job['url'],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _JobRow extends StatelessWidget {
  final String role;
  final String company;
  final String location;
  final String stipend;
  final String? url;

  const _JobRow({
    required this.role,
    required this.company,
    required this.location,
    required this.stipend,
    this.url,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        WidgetDetailModal.show(
          context: context,
          title: role,
          category: 'Career Hiring Alert',
          icon: Icons.work_outline_rounded,
          iconColor: context.colors.coral,
          subtitle: '$company • $location',
          body: '$company is hiring for $role ($location). Offered compensation package: $stipend.',
          keyValues: {
            "Company": company,
            "Salary": stipend,
            "Location": location,
          },
          actionUrl: url ?? 'https://linkedin.com/jobs',
          actionLabel: url != null ? 'View Job Listing' : 'View Job on LinkedIn',
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.colors.canvas,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(role, style: NezTextStyle.displayLarge(fontSize: 13.5), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('$company • $location', style: NezTextStyle.bodySmall(fontSize: 10.5, color: context.colors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            SizedBox(width: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: context.colors.lavender.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                stipend,
                style: NezTextStyle.eyebrow(color: context.colors.lavenderDark, fontSize: 9.5).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
