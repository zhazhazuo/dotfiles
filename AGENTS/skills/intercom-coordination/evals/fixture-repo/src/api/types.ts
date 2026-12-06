export interface Payment {
  id: string;
  tenantId: string;
  amountCents: number;
  // The currency code. The client sends ISO 4217, the ledger stores ISO 4217.
  currencyCode: string;
  // The field that the migration renames. Old clients send `currency`.
  settledAt: string | null;
}

export interface Tenant {
  id: string;
  name: string;
  plan: "free" | "pro" | "enterprise";
}
