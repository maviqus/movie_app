import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

// Widget hiển thị trạng thái loading khi tải thêm dữ liệu với giao diện đẹp
class LoadMoreWidget extends StatelessWidget {
  final bool isLoading;
  final bool hasError;
  final bool hasReachedEnd;
  final String? errorMessage;
  final VoidCallback? onRetry;

  const LoadMoreWidget({
    super.key,
    this.isLoading = false,
    this.hasError = false,
    this.hasReachedEnd = false,
    this.errorMessage,
    this.onRetry,
  });

  // Custom footer cho SmartRefresher
  static Widget buildCustomFooter() {
    return CustomFooter(
      builder: (BuildContext context, LoadStatus? mode) {
        Widget body;
        switch (mode) {
          case LoadStatus.idle:
            body = Text(
              "Kéo lên để tải thêm",
              style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 14),
            );
            break;
          case LoadStatus.loading:
            body = Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LoadingAnimationWidget.discreteCircle(
                  color: Colors.redAccent,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  "Đang tải...",
                  style: GoogleFonts.urbanist(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            );
            break;
          case LoadStatus.failed:
            body = Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(26),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.withAlpha(77)),
              ),
              child: Text(
                "Tải thất bại! Nhấn để thử lại",
                style: GoogleFonts.urbanist(
                  color: Colors.redAccent,
                  fontSize: 14,
                ),
              ),
            );
            break;
          case LoadStatus.canLoading:
            body = Text(
              "Thả để tải thêm",
              style: GoogleFonts.urbanist(
                color: Colors.redAccent,
                fontSize: 14,
              ),
            );
            break;
          case LoadStatus.noMore:
          default:
            body = Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.withAlpha(26),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    "Đã tải hết phim",
                    style: GoogleFonts.urbanist(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
            break;
        }
        return SizedBox(height: 60.0, child: Center(child: body));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingAnimationWidget.threeArchedCircle(
                color: Colors.redAccent,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                'Đang tải thêm phim...',
                style: GoogleFonts.urbanist(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (hasError) {
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.withAlpha(26),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.withAlpha(77)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: Colors.redAccent, size: 32),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Có lỗi xảy ra khi tải dữ liệu',
              style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(
                  'Thử lại',
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    if (hasReachedEnd) {
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.withAlpha(26),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.withAlpha(77)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 20),
            const SizedBox(width: 8),
            Text(
              'Đã hiển thị tất cả phim',
              style: GoogleFonts.urbanist(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
