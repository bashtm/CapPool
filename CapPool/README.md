# 💼 CapPool – Decentralized Investment Deal Protocol on Stacks

**CapPool** is a Clarity-based smart contract for managing peer-to-peer investment deals between entrepreneurs and investors. It enables capital pooling, profit-sharing agreements, and automated return disbursement — all without intermediaries.

---

## ⚡ Key Features

* **Propose Investment Deals**: Entrepreneurs can propose deals requiring capital, with defined profit share and maturity period.
* **Invest Capital**: Investors can fund active deals if they have sufficient capital in their portfolio.
* **Mature Deals**: Entrepreneurs can return funds plus agreed profits to investors after the maturity period.
* **Portfolio Tracking**: Each user has a virtual portfolio tracked on-chain.
* **Deal Lifecycle**: Deals progress through phases: `PROPOSED` → `ACTIVE` → `CLOSED`.

---

## 🧠 Smart Contract: `CapPool`

### 📌 Constants (Error Codes)

| Constant                     | Code | Description                       |
| ---------------------------- | ---- | --------------------------------- |
| `ERR-PERMISSION-DENIED`      | 400  | Caller is not authorized          |
| `ERR-DEAL-ALREADY-INVESTED`  | 401  | Deal already funded               |
| `ERR-PORTFOLIO-INSUFFICIENT` | 402  | Insufficient portfolio balance    |
| `ERR-DEAL-UNAVAILABLE`       | 403  | Deal does not exist or is invalid |
| `ERR-MATURITY-PENDING`       | 404  | Deal not yet matured              |

---

## 📋 Data Structures

### 🔁 `investment-deals` (map)

Tracks all investment proposals.

* `deal-id`: Unique identifier
* `entrepreneur`: Deal creator
* `investor`: Optional – becomes set when deal is funded
* `capital-required`: Investment amount requested
* `profit-share`: % profit promised to investor (e.g., 20 = 20%)
* `maturity-period`: In blocks
* `activation-block`: Block at which investment was made
* `deal-phase`: `"PROPOSED"`, `"ACTIVE"`, `"CLOSED"`

---

### 💰 `investor-portfolios` (map)

Tracks virtual balances for each principal (entrepreneurs and investors).

---

## 🔧 Public Functions

### 1. `propose-deal (capital-required uint, profit-share uint, maturity-period uint)`

Entrepreneur proposes a new investment deal.

* Adds new entry to `investment-deals`
* **Returns**: `(ok deal-id)`

---

### 2. `invest-in-deal (deal-id uint)`

Investor funds a proposed deal if:

* They haven’t invested already

* They have enough balance

* Deal is still in `PROPOSED` state

* **Effects**:

  * Transfers capital from investor to entrepreneur
  * Sets `deal-phase` to `"ACTIVE"`

* **Returns**: `(ok true)` or `(err ...)`

---

### 3. `execute-returns (deal-id uint)`

Entrepreneur returns investment + profit after maturity.

* Valid only for `ACTIVE` deals

* Calculates and transfers capital + profit to investor

* Changes deal status to `"CLOSED"`

* **Returns**: `(ok true)` or `(err ...)`

---

## 🔍 Read-Only Functions

### `get-deal (deal-id uint)`

Returns full data about a deal.

---

### `get-portfolio-value (user principal)`

Returns a user's portfolio balance.

---

## 🧪 Example Workflow

1. **Entrepreneur Proposes a Deal**

```clojure
(propose-deal u5000 u20 u300) ;; 5000 tokens, 20% profit, 300 block maturity
```

2. **Investor Funds Portfolio**

```clojure
(map-set investor-portfolios 'SP...INVESTOR u6000)
```

3. **Investor Invests**

```clojure
(invest-in-deal u1)
```

4. **After Maturity Period Expires**

```clojure
(execute-returns u1)
```

---

## 💡 Future Enhancements

* **Token integration** with real SIP-010 tokens
* **Support for multiple investors per deal**
* **Early withdrawal / refund logic**
* **Event logging for proposals, investments, and settlements**
* **Deal ratings or verification tiers**

---

## 🔐 Security Considerations

* All balances are tracked internally — users must trust the system to reflect actual capital.
* Ensure external mechanisms (or admin functions) allow funding/withdrawing balances.
* No real token transfers are implemented in this version.

---
