# Fintech Loan Funnel Analysis

This is a data analytics case study based on a training dataset.
It was completed between October 2026 and November 2026.
The analysis uses SQL on PostgreSQL, Power BI and DAX.
The dataset holds 235,000 loan applications from Q1 and Q2 2025.

## Business question

In Q2 2025, marketing spend rose 25%, from VND 20bn to VND 25bn.
Loan applications rose 35%, from 100,000 to 135,000.
Yet disbursed value fell 14.8%, from VND 2,401bn to VND 2,045bn.
This is a fall of VND 356bn.
The case study asks what drove the decline.
It also asks where the business should act first.

## Approach

- The data was checked before any analysis.
  The checks cover the grain of the fact tables and the customer table.
  They also cover the row count after joins.
  They also cover the text values used in filters.
  They check whether any rejected application was disbursed.
- Disbursed value was split into four drivers.
  These are applications, approval rate, disbursement rate and average disbursed amount.
  Multiplied together, the four drivers give disbursed value.
- The change from Q1 to Q2 was attributed to each driver with log share attribution.
  This method does not depend on the order of the drivers.
- The drivers were tracked by month to find when the change began.
- The change in approval rate was split into a mix effect and a rate effect.
  This shows whether the mix of groups changed or each group got worse.
- Applications were segmented by channel, customer type, risk band, occupation and income band.
- One hypothesis was tested link by link.
  Lower income may lead to a lower limit.
  A lower limit may lead the customer to decline the offer.
- Channels were compared on cost per lead and on cost per disbursed loan.
- The findings were presented in a Power BI report with four pages.

## Key findings

In short, the mix of applications changed, not their number.
All figures compare Q1 2025 with Q2 2025, unless stated otherwise.
Channel names are labels in the training dataset.
The existing channels are Affiliate, Facebook and Google Search.

1. **The decline came from conversion, not volume.**
   More applications added VND 666bn of disbursed value.
   A lower approval rate took away VND 490bn.
   A lower disbursement rate took away VND 170bn.
   Smaller loans took away VND 362bn.
   Together, these three drivers took away VND 1,022bn.
   The approval rate fell from 55.0% to 44.1%.
   The disbursement rate fell from 87.0% to 80.6%.
   The average disbursed amount fell 15.0%, or VND 7.5m, to VND 42.6m.
2. **All three conversion drivers broke in April and then held flat.**
   The approval rate fell from 54.7% in March to 44.2% in April.
   The disbursement rate fell from 87.2% to 80.5%.
   The average disbursed amount was VND 42.4m in April instead of VND 50.3m in March.
   Applications rose almost 30% in the same month.
   The pattern points to a single change in April rather than a gradual decline.
3. **TikTok brought 45% of Q2 applications but approved only 18%.**
   TikTok was a new channel in Q2.
   Its approval rate was 18.0%.
   The existing channels approved between 61.5% and 66.7%.
   Even in risk band A, TikTok approved 18.0%, against 64.4% to 68.0% elsewhere.
   The figures below are for Q2, with TikTok first and the existing channels second.
   Credit score, income and age are averages.
   - Credit score: 575 against 670 to 695.
   - Monthly income: VND 12.0m against VND 23.1m to 27.6m.
   - Age: 26.5 against 32.1 to 34.9.
   - Share in risk bands D and E: 63.7% against 5.9% to 15.8%.
   - Share in unstable jobs: 73.2% against 6.4% to 20.6%.
   - Rejected as duplicate or suspicious: 12.5% against 0%.
   - Rejected because income was not verified: 19.4% against 2.6% to 5.4%.

   Unstable jobs are freelancers, gig workers, students and part time workers.
4. **The bigger the gap between limit and request, the fewer customers took the loan.**
   New customers rose from 21% to 52% of approvals.
   Existing customers disbursed 90% in both quarters.
   New customers disbursed 76% in Q1 and 72% in Q2.
   With a limit below 70% of the request, 71% of existing channel approvals were disbursed in Q1.
   The same group reached 61% in Q2.
   TikTok reached 51% in Q2.
   With a limit of 100% or more, all three groups reached 100%.
   The recorded reasons in Q2 were no response (31%), limit too low (27%), interest rate (18%), contract not completed (15%) and account validation (9%).
5. **Lower earners more often got less than they asked for.**
   This explains only part of the fall in disbursement.
   Approved applicants earning under VND 13m a month rose from 7.0% to 21.9% of approvals.
   In Q2, 22.4% of them got a limit below 70% of their request.
   This compares with 18.9% in the VND 13m to 22.5m band.
   It was 14.6% in the VND 22.5m and above band.
   In the lowest band, 8.2% declined because the limit was too low.
   The other two bands were at 5.6% and 3.6%.
   The disbursement rate in the lowest band was 71.5%, against 78.8% and 86.3%.
   So 28.5 in every 100 approvals in the lowest band were not disbursed.
   A low limit accounts for 8.2 of those 28.5, which is less than a third.
6. **The fall in loan size reflects the change in customer mix, not lower limits.**
   New customers rose from 18.7% to 46.8% of disbursed loans.
   New customers take much smaller loans than existing customers.
   Within each group, the average disbursed amount held steady.
   For existing customers it was VND 58.0m in Q2 instead of VND 56.0m in Q1.
   For new customers it was VND 25.2m in Q2 instead of VND 25.0m in Q1.
   Within each group, limits relative to requests rose, and so did drawdown.
   In Q2, new customers earned VND 12m to 19m a month and asked for VND 25m to 45m.
   Existing customers earned about VND 30m and asked for about VND 70m.
7. **Q2 budget moved to the cheapest leads and away from the channel generating the most loans per VND.**
   TikTok received VND 10.5bn, which was 42% of Q2 marketing spend.
   It produced VND 137.8bn, which was 6.7% of Q2 disbursed value.
   Google Search spend was cut by 43%, from VND 9.5bn to VND 5.4bn.
   Google Search disbursed value fell by VND 487.9bn.
   In Q1, 78% of Google Search applicants were existing customers.
   Google Search lost 15,000 existing customer applications.
   The link between budget and disbursed value is a strong association, not a tested cause.
8. **TikTok was the cheapest channel per lead but the most expensive per disbursed loan.**
   Its cost per lead was VND 134,615.
   The existing channels ranged from VND 140,260 to VND 160,920.
   Its cost per disbursed loan was VND 1,371,653.
   The existing channels ranged from VND 330,984 to VND 397,389.
   This is 3.5 to 4.1 times the cost of the existing channels.
   Each VND 1bn spent on TikTok came with VND 13bn of disbursed loans.
   The existing channels ranged from VND 111bn to VND 158bn.
9. **The data shows no sign of product mix, slower processing or limit cuts.**
   There is only one loan product.
   Loans took 3.0 days to disburse in both quarters.
   Limits rose relative to requests.

## Recommendations

These recommendations are the analyst's view.
They have not been implemented.

1. **Judge channels on cost per disbursed loan, not cost per lead.**
   On cost per lead, TikTok looked like the best channel.
   Owner: Performance Marketing with Finance.
2. **Restore the Google Search budget in stages and measure each step.**
   Google Search had the most disbursed value per VND 1bn of spend in Q2.
   Owner: Performance Marketing.
3. **Cap TikTok spend until the 18% approval rate is explained.**
   Review the TikTok assessment criteria with Risk.
   Add income verification and duplicate checks.
   Then retest on a capped budget.
   Owner: Growth Marketing with Risk.

## Evidence level

This section follows the evidence level stated in the report.

- The decomposition reconciles exactly to the VND 356bn fall in disbursed value.
- The link to the budget shift is a strong association.
  It is not a tested cause.
- Seasonality cannot be separated without data from the prior year.
- Disbursed value is not profit.
- The assessment criteria cannot be tested yet.
  There are no policy documents to review.

## Report pages

The full report is in [report/CS1_report.pdf](report/CS1_report.pdf).
It has four pages.
The images below show each page as exported.

### 1. Executive Summary

This page sets out the business problem, the answer, the insights and the recommendations.

![Executive Summary page](images/page_01.png)

### 2. Overview

This page shows the headline measures, the change in disbursed value by driver and the monthly trend.

![Overview page](images/page_02.png)

### 3. Customer

This page shows who applied through each channel, who was approved and who took the loan.

![Customer page](images/page_03.png)

### 4. Root Cause

This page shows how the Q2 budget moved and what each channel cost per lead and per disbursed loan.

![Root Cause page](images/page_04.png)

## SQL

The queries are in [sql/cs1_queries.sql](sql/cs1_queries.sql).
They run on PostgreSQL against the schema `case1_finance`.
They use the tables `loan_application`, `credit_assessment`, `loan_disbursement`, `customer_profile` and `marketing_performance`.
The file is organised in numbered sections, in this order.

1. **Data checks.**
   These check the grain of the fact tables and the customer table.
   They check the row count after joins.
   They count applications per quarter.
   They list the text values used in filters.
   They check that no rejected application was disbursed.
   They also check the date format and the channel labels in the marketing table.
2. **Funnel overview.**
   These calculate the four funnel drivers by quarter.
   They measure the change in each driver from Q1 to Q2.
   They compare the product of the four driver ratios with the ratio of disbursed values.
   They also track the drivers by month.
3. **Channel mix.**
   These build a scorecard for each channel by quarter.
   They measure the change in disbursed value by channel.
   They compare approval rates by channel and customer type.
   They split the change in approval rate into a mix effect and a rate effect.
4. **Customer profile.**
   These profile applicants by channel.
   They cover credit score, income, age, risk band, occupation and customer type.
   They also compare rejection reasons by channel.
5. **After approval.**
   These show what happened after approval, by channel and by customer type.
   They measure the reasons for not disbursing.
   They compare the approved limit with the amount requested.
   They show the disbursement rate by limit as a share of the request.
6. **Income chain.**
   These show the income spread of approved applicants by customer group.
   They then follow each income band from limit to declined offer to disbursement.
7. **Loan size.**
   These compare the average disbursed amount by customer type.
   They also compare income and requested amount by customer group.
8. **Marketing efficiency.**
   These measure spend and budget share by channel.
   They compare cost per lead with cost per disbursed loan.
   They do this for each channel and for the whole company.

Each query has a short comment that says what it does.
The queries join the fact tables on the application and the customer.
Conditional counts use `count(*) filter (where ...)`.
Window functions give each group's share of its quarter.
The function `percentile_cont` shows the income spread used to choose the income band thresholds.
The clause `group by rollup` adds a total row.
Values are cast to numeric before division.
The function `nullif` guards against division by zero.

## Tools

- SQL on PostgreSQL
- Power BI
- DAX
