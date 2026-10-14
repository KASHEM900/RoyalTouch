# CDBL Bulk Receive Debug Instructions

## Changes Made

### 1. Defensive JSON Parsing (user_codes_model.dart)
- `userCodesFromJson()` now safely parses JSON and logs errors
- Returns empty list `[]` instead of crashing on null/parse errors
- `UserCodes.fromJson()` converts all fields safely: `json["field"] != null ? json["field"].toString() : ''`

### 2. Fetch-Once Guard (cdbl_payment_controller.dart)
- Added `hasFetchedCdblBulk` observable to track first fetch attempt
- After first fetch (success or failure), `hasFetchedCdblBulk` is set to `true`
- Prevents repeated retry loops when parsing fails

### 3. Network Logging (remote_service.dart - NEW)
- `fetchCdblBulkReceive()` now logs the full response body before parsing:
  ```
  [RemoteService] fetchCdblBulkReceive: response body -> <full JSON here>
  ```
- Logs parse errors if they occur:
  ```
  [RemoteService] fetchCdblBulkReceive: parse error -> <error message>
  ```
- Logs HTTP errors:
  ```
  [RemoteService] fetchCdblBulkReceive: HTTP 400
  ```

### 4. UI Call Guard (wallet.dart)
- `_payCdblWidget()` only calls fetch if:
  - `cdbBulkUserList.isEmpty` AND
  - `!isCdblBulkLoading.value` AND  
  - `!hasFetchedCdblBulk.value`
- This prevents tight retry loops

## How to Reproduce and Debug

1. **Stop the current app** (Ctrl+C in Flutter terminal or kill the emulator)

2. **Do a clean build:**
   ```powershell
   cd "e:\ROYAL SOFTWARE\Royal Next New\royal_next_new"
   flutter clean
   flutter pub get
   flutter run
   ```

3. **Navigate to Pay CDBL tab** in the app

4. **Look at the logs** (flutter run output). You should see:
   ```
   [CdblPaymentController] fetchCdblBulkReceive: calling RemoteService
   [RemoteService] fetchCdblBulkReceive: response body -> { ... JSON response ... }
   [CdblPaymentController] fetchCdblBulkReceive: response -> [ ... parsed list ... ]
   [CdblPaymentController] fetchCdblBulkReceive: finished, isCdblBulkLoading=false, hasFetched=true
   ```

5. **If you see a parse error:**
   ```
   [RemoteService] fetchCdblBulkReceive: response body -> { ... actual JSON ... }
   [RemoteService] fetchCdblBulkReceive: parse error -> <error>
   [CdblPaymentController] fetchCdblBulkReceive: error -> <error>
   ```

6. **Copy the response body** from the logs (the full JSON after "response body ->")
   - Share this JSON so we can update the parser to match the server's structure

## Expected Outcomes

### Success Case
- Spinner shows while loading
- After response received, spinner stops
- List of accounts appears with SL | RCode | Name columns
- Each row has a checkbox for selection
- Selected account shows amount input field
- "Pay Now" button becomes clickable

### Error Case (Malformed JSON)
- Spinner shows while loading
- After response received, spinner stops
- "No accounts available" message appears (because parsing failed)
- Logs show parse error with exact error message
- Logs show the raw response body

### Error Case (HTTP Error)
- Spinner shows while loading
- HTTP error code logged (e.g., 400, 500)
- "No accounts available" message appears
- Controller prints HTTP status code

## Next Steps

After you run with these changes and see the logs:

1. **If parsing succeeds**: Great! The UI should show the account list.
2. **If parsing fails**: Share the full response body from logs. We'll update the parser to match the server's JSON structure.
3. **If HTTP fails**: Share the status code and response body. We'll need to check server-side or network configuration.

## Files Modified

- `lib/model/user_codes_model.dart` - Defensive JSON parsing
- `lib/controller/cdbl_payment_controller.dart` - Fetch guard logic
- `lib/network/remote_service.dart` - Response logging (NEW)
- `lib/widgets/items/wallet.dart` - UI fetch guard (NEW)
