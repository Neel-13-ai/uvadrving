# Next.js API Integration Guide — Course Pricing

Integration reference for consuming the **UVA Driving Course** public `GET` endpoint for **Course Pricing** in a Next.js application.

- **Base URL:** `https://api-prod.uvadrivingcourse.com`
- **Authentication:** Not required for the public `GET` endpoint.

---

## 1. Endpoint Overview

| Feature | Method | Endpoint | Full URL |
| :--- | :--- | :--- | :--- |
| **Course Pricing** | `GET` | `/api/Pricing` | `https://api-prod.uvadrivingcourse.com/api/Pricing` |

---

## 2. Live API Response (`GET /api/Pricing`)

Returns a JSON array of course pricing items.

```json
[
  {
    "pricingId": 2,
    "courseName": "Driving Lesson",
    "pricePerHour": 45.00,
    "currencySymbol": "$",
    "isActive": true,
    "updatedAt": "2026-11-17T04:50:09.7359602"
  },
  {
    "pricingId": 3,
    "courseName": "Course1",
    "pricePerHour": 10.00,
    "currencySymbol": "$",
    "isActive": true,
    "updatedAt": "2026-11-14T15:01:47.1829741"
  }
]
```

**Field Notes:**
- `pricingId`: Unique integer ID
- `courseName`: Display name of the course/plan
- `pricePerHour`: Numeric hourly rate (e.g., `45.00`)
- `currencySymbol`: Currency symbol string (e.g., `"$"`)
- `isActive`: Boolean — filter `isActive === true` (the admin app displays the first active record when showing a single primary rate)
- `updatedAt`: `string | null` (ISO 8601 timestamp)

---

## 3. Next.js Implementation

### TypeScript Type & Fetch Helper (`lib/uva-pricing.ts`)

```ts
export const API_BASE_URL =
  process.env.NEXT_PUBLIC_API_BASE_URL ?? "https://api-prod.uvadrivingcourse.com";

export interface PricingItem {
  pricingId: number;
  courseName: string;
  pricePerHour: number;
  currencySymbol: string;
  isActive: boolean;
  updatedAt: string | null;
}

export async function fetchPricing(): Promise<PricingItem[]> {
  const res = await fetch(`${API_BASE_URL}/api/Pricing`, {
    next: { revalidate: 60 },
  });
  if (!res.ok) {
    throw new Error(`Failed to fetch pricing: ${res.status}`);
  }
  const data = await res.json();
  const items: PricingItem[] = Array.isArray(data) ? data : [data];
  return items.filter((item) => item.isActive);
}
```

### Example Usage in a Next.js Server Component

```tsx
import { fetchPricing } from "@/lib/uva-pricing";

export default async function PricingSection() {
  const pricingList = await fetchPricing();
  const primaryPricing = pricingList[0] ?? null;

  if (!primaryPricing) {
    return null;
  }

  return (
    <section>
      <h2>{primaryPricing.courseName}</h2>
      <p>
        {primaryPricing.currencySymbol}
        {primaryPricing.pricePerHour.toFixed(2)} / hour
      </p>
    </section>
  );
}
```
