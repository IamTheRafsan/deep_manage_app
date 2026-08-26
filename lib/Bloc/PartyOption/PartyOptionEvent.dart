/// Events for the shared party-options bloc. One bloc class serves both report
/// pickers; the event chosen at construction time decides which list it loads.
abstract class PartyOptionEvent {}

/// Load the distinct customers (from sales) for the Customer Report picker.
class LoadCustomerParties extends PartyOptionEvent {}

/// Load the distinct suppliers (from purchases) for the Supplier Report picker.
class LoadSupplierParties extends PartyOptionEvent {}
