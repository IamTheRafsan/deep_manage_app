/// Every permission the server recognises, in the order the backend declares them.
///
/// Must match `Enum/Permission.java` exactly. Anything listed here that the
/// server does not know is not ignored — Jackson refuses the whole request body,
/// so the role cannot be saved at all and the owner gets an opaque 500 with no
/// hint as to which checkbox caused it. This list had drifted fourteen entries
/// ahead of the enum (tax rates, coupons, payment collections, shop settings),
/// which meant "Select All" always produced a role that could not be saved.
///
/// Those four features do have controllers on the server; they simply have no
/// permission checks on them yet, so there is nothing to grant. When the checks
/// are added, add the enum values first and these entries second.
const List<String> allPermissions = [
  "VIEW_USER","CREATE_USER","UPDATE_USER","DELETE_USER",
  "VIEW_ROLE","CREATE_ROLE","UPDATE_ROLE","DELETE_ROLE",
  "VIEW_PRODUCT","CREATE_PRODUCT","UPDATE_PRODUCT","DELETE_PRODUCT",
  "VIEW_BRAND","CREATE_BRAND","UPDATE_BRAND","DELETE_BRAND",
  "VIEW_CATEGORY","CREATE_CATEGORY","UPDATE_CATEGORY","DELETE_CATEGORY",
  "VIEW_PURCHASE","CREATE_PURCHASE","UPDATE_PURCHASE","DELETE_PURCHASE",
  "VIEW_SALE","CREATE_SALE","UPDATE_SALE","DELETE_SALE",
  "VIEW_STOCK","CREATE_STOCK","UPDATE_STOCK","DELETE_STOCK",
  "VIEW_WEIGHT_LESS","CREATE_WEIGHT_LESS","UPDATE_WEIGHT_LESS","DELETE_WEIGHT_LESS",
  "VIEW_WEIGHT_WASTAGE","CREATE_WEIGHT_WASTAGE","UPDATE_WEIGHT_WASTAGE","DELETE_WEIGHT_WASTAGE",
  "VIEW_WAREHOUSE","CREATE_WAREHOUSE","UPDATE_WAREHOUSE","DELETE_WAREHOUSE",
  "VIEW_OUTLET","CREATE_OUTLET","UPDATE_OUTLET","DELETE_OUTLET",
  "VIEW_EXPENSE","CREATE_EXPENSE","UPDATE_EXPENSE","DELETE_EXPENSE",
  "VIEW_EXPENSE_CATEGORY","CREATE_EXPENSE_CATEGORY","UPDATE_EXPENSE_CATEGORY","DELETE_EXPENSE_CATEGORY",
  "VIEW_DEPOSIT","CREATE_DEPOSIT","UPDATE_DEPOSIT","DELETE_DEPOSIT",
  "VIEW_DEPOSIT_CATEGORY","CREATE_DEPOSIT_CATEGORY","UPDATE_DEPOSIT_CATEGORY","DELETE_DEPOSIT_CATEGORY",
  "VIEW_PAYMENT_TYPE","CREATE_PAYMENT_TYPE","UPDATE_PAYMENT_TYPE","DELETE_PAYMENT_TYPE",
  "VIEW_PURCHASE_REPORT","VIEW_SALE_REPORT","VIEW_CUSTOMER_SALE_REPORT",
  "VIEW_EXPENSE_REPORT","VIEW_SUPPLIER_REPORT","VIEW_STOCK_REPORT",
  "VIEW_PROFIT_LOSS_REPORT","VIEW_DASHBOARD","VIEW_AUDIT_LOG",
];
