export interface CommissionPolicy {
  calculateCommission(amount: number): number;
}

/** FR-10: fixed-percentage commission, configurable via COMMISSION_PERCENT env var. */
export class FixedCommissionPolicy implements CommissionPolicy {
  calculateCommission(amount: number): number {
    const percent = parseFloat(process.env.COMMISSION_PERCENT || '10');
    return Math.round(amount * (percent / 100) * 100) / 100;
  }
}
