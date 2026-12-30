# My Budget

A personal monthly budgeting app in Kenyan shillings.

- Plan each month once: income, savings (pay yourself first), fixed and variable expenses.
- Record spending by pasting M-Pesa or I&M bank messages (amount, payee, date and transaction cost are read for you), or add cash spending by hand.
- Home shows what is safe to spend today, warnings near your limits and where your money is going.
- Reports compare planned against actual for every month.

It is a single web page (`index.html`) that stores everything in your own Supabase database, hosted free on GitHub Pages, and it can be installed on your phone like an app.

## Files

| File | What it is |
|---|---|
| `index.html` | The whole app |
| `config.js` | Your Supabase URL and anon key (fill these in) |
| `supabase/schema.sql` | Creates the database tables, privacy rules and report views |
| `manifest.webmanifest`, `sw.js`, `icons/` | Make it installable on your phone |

## Set-up summary

1. **Supabase**: create a project, run `supabase/schema.sql` in the SQL Editor, set the Site URL to your GitHub Pages address, and add `{{ .Token }}` to the Magic Link email template so you receive a sign-in code.
2. **config.js**: paste your Project URL and anon (publishable) key.
3. **GitHub Pages**: Settings → Pages → Deploy from branch → `main` / root.
4. **Phone**: open the Pages link in Chrome → ⋮ → Add to Home screen.
5. After you have signed in once, turn off new sign-ups in Supabase (Authentication → Sign In / Providers → Allow new users to sign up).

## Your data

Every expense and income is a row in the `entries` table: date, month, kind, amount, category, note (who you paid), reference code. Two views are ready for analysis:

```sql
-- Spending per category per month
select month, category, total from spending_by_month_category order by month, total desc;

-- Monthly totals, including transaction costs
select * from monthly_totals order by month;
```

Download any table as CSV from the Supabase Table Editor for Excel or Google Sheets.
