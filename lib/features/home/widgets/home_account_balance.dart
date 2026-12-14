import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/data/models/saving_account_models.dart';
import 'package:ameenx/features/accounts/bloc/saving_account_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// ระยะขอบซ้าย/ขวา — ให้ตรงกับแถวคำทักทายด้านบน (padding 18)
const double _hPad = 18;

/// ยอดเงินบัญชีบนหน้า Home — ปัดซ้าย/ขวาเมื่อมีหลายบัญชี พร้อมจุดบอกตำแหน่ง
class HomeAccountBalance extends StatefulWidget {
  const HomeAccountBalance({super.key});

  @override
  State<HomeAccountBalance> createState() => _HomeAccountBalanceState();
}

class _HomeAccountBalanceState extends State<HomeAccountBalance> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SavingAccountCubit, SavingAccountState>(
      builder: (context, state) {
        switch (state) {
          case SavingAccountLoaded(:final accounts) when accounts.isNotEmpty:
            final safeIndex = _index.clamp(0, accounts.length - 1);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 66,
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: accounts.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (_, i) =>
                        _AccountBalanceTile(account: accounts[i]),
                  ),
                ),
                if (accounts.length > 1) ...[
                  const Gap(8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _hPad),
                    child: Row(
                      children: [
                        for (var i = 0; i < accounts.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == safeIndex ? 20 : 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: i == safeIndex
                                  ? AppColors.primary
                                  : AppColors.border,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          case SavingAccountLoaded():
            return _placeholder('ไม่พบบัญชีเงินฝาก');
          case SavingAccountFailure(:final message):
            return GestureDetector(
              onTap: () => context.read<SavingAccountCubit>().load(),
              child: _placeholder('$message (แตะเพื่อลองใหม่)'),
            );
          default:
            return _placeholder('กำลังโหลด...');
        }
      },
    );
  }

  Widget _placeholder(String text) => Container(
    height: 66,
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.symmetric(horizontal: _hPad),
    child: Text(
      text,
      style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
    ),
  );
}

class _AccountBalanceTile extends StatelessWidget {
  final SavingAccountItem account;
  const _AccountBalanceTile({required this.account});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _hPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'บัญชี${account.accTypeDesc ?? account.accType}',
            style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
          ),
          const Gap(8),
          Text(
            formatCurrency(account.balance ?? 0),
            style: AppTextStyles.s24.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
