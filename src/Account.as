dictionary accounts;
dictionary accountsQueue;

class Account {
    string id;
    string name;
    int64  timestamp = 0;
}

void AddAccountQueue(Account@ account) {
    accountsQueue.Set(account.id, @account);
}

Account@ GetAccount(const string&in id) {
    Account@ account;
    accounts.Get(id, @account);
    return account;
}

void NameLoopAsync() {
    while (true) {
        sleep(1000);

        if (accountsQueue.GetSize() == 0) {
            continue;
        }

        string[] accountIds = accountsQueue.GetKeys();
        dictionary results = NadeoServices::GetDisplayNamesAsync(accountIds);
        for (int i = accountIds.Length - 1; i >= 0; i--) {
            auto account = cast<Account>(accountsQueue[accountIds[i]]);
            if (results.Exists(account.id)) {
                account.name = string(results[account.id]);
                account.timestamp = Time::Stamp;
            }
            accounts.Set(account.id, @account);
            accountsQueue.Delete(account.id);
        }
    }
}
