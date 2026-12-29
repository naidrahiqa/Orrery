sealed class LedgerException implements Exception {
  const LedgerException(this.debugMessage);

  final String debugMessage;

  @override
  String toString() => '$runtimeType: $debugMessage';
}

class InvalidLedgerInputException extends LedgerException {
  const InvalidLedgerInputException(super.debugMessage);
}

class InsufficientFundsException extends LedgerException {
  const InsufficientFundsException([super.debugMessage = 'insufficient funds']);
}

class NotFoundLedgerException extends LedgerException {
  const NotFoundLedgerException(super.debugMessage);
}

class AgendaStateException extends LedgerException {
  const AgendaStateException(super.debugMessage);
}

class LinkedEntryException extends LedgerException {
  const LinkedEntryException(super.debugMessage);
}
