# Service Provider Network – Production Ready

A decentralized marketplace smart contract built with **Clarity** on the **Stacks blockchain**, enabling service providers to register, list services, receive payments in STX, and get rated by users.

This contract creates a simple, transparent, and trust-minimized marketplace for digital or physical services.

---

## 🚀 Overview

The **Service Provider Network** allows:

* ✅ Service providers to register
* ✅ Providers to list paid services
* ✅ Users to purchase services using STX
* ✅ Users to rate providers
* ✅ Contract ownership management

The contract is designed to be lightweight, gas-efficient, and production-ready.

---

## 🏗 Contract Architecture

### Constants (Error Codes)

| Code | Constant                 | Meaning                   |
| ---- | ------------------------ | ------------------------- |
| u1   | `ERR-UNAUTHORIZED`       | Caller is not authorized  |
| u2   | `ERR-INVALID-SERVICE`    | Invalid service or rating |
| u3   | `ERR-INSUFFICIENT-FUNDS` | Not enough STX            |
| u4   | `ERR-NOT-PROVIDER`       | Provider does not exist   |
| u5   | `ERR-TRANSFER-FAILED`    | STX transfer failed       |

---

### Data Variables

| Variable           | Type      | Description               |
| ------------------ | --------- | ------------------------- |
| `contract-owner`   | principal | Owner of the contract     |
| `provider-counter` | uint      | Total number of providers |
| `service-counter`  | uint      | Total number of services  |

---

### Maps

#### `providers`

Stores registered providers.

```clarity
{
  owner: principal,
  name: (string-ascii 64),
  rating: uint,
  registered-at: uint
}
```

---

#### `services`

Stores services listed by providers.

```clarity
{
  provider-id: uint,
  name: (string-ascii 64),
  price: uint,
  active: bool
}
```

---

#### `ratings`

Stores ratings given by users.

```clarity
principal → uint
```

---

## 📌 Public Functions

---

### 1️⃣ Register Provider

```clarity
(register-provider (name (string-ascii 64)))
```

Registers the caller as a service provider.

**Returns:** `provider-id`

✔ Automatically:

* Assigns unique provider ID
* Stores registration block height
* Sets initial rating to `0`

---

### 2️⃣ Add Service

```clarity
(add-service (provider-id uint) (name (string-ascii 64)) (price uint))
```

Adds a new service under a provider.

**Requirements:**

* Provider must exist
* Caller must own the provider profile
* Price must be greater than 0

**Returns:** `service-id`

---

### 3️⃣ Purchase Service

```clarity
(purchase-service (service-id uint))
```

Purchases an active service using STX.

**Requirements:**

* Service must exist
* Service must be active
* Caller must have enough STX

**Returns:** `true`

⚠ Current implementation transfers STX using `stx-transfer?`.

---

### 4️⃣ Rate Provider

```clarity
(rate-provider (provider-id uint) (rating uint))
```

Rates a provider.

**Requirements:**

* Provider must exist
* Rating must be ≤ 5

**Returns:** `true`

---

### 5️⃣ Transfer Ownership

```clarity
(transfer-ownership (new-owner principal))
```

Transfers contract ownership.

**Requirements:**

* Only current contract owner can call

---

## 📖 Read-Only Functions

| Function                    | Description            |
| --------------------------- | ---------------------- |
| `get-provider(provider-id)` | Returns provider data  |
| `get-service(service-id)`   | Returns service data   |
| `get-owner()`               | Returns contract owner |

---

## 🔐 Security Design

* Ownership verification using `tx-sender`
* Provider authorization checks
* Price validation (> 0)
* Rating capped at 5
* Controlled contract ownership transfer
* Use of `asserts!` for early failure

---

## 💡 Example Flow

1. User calls `register-provider`
2. Provider calls `add-service`
3. Customer calls `purchase-service`
4. Customer calls `rate-provider`

---

## 📊 Data Tracking

* Provider count auto-increments
* Service count auto-increments
* Ratings stored per principal
* Block height stored at registration

---

## ⚙ Deployment

Deploy using:

* Clarinet
* Stacks CLI
* Hiro Wallet

Ensure you have:

* STX for deployment fees
* Proper network configuration (Devnet/Testnet/Mainnet)

---

## 🛠 Future Improvements

* Escrow-based payments instead of direct transfer
* Aggregate rating calculation
* Multiple ratings per provider
* Service deactivation function
* Provider verification badges
* Dispute resolution mechanism
* Event logging

---

## 📄 License

MIT License


