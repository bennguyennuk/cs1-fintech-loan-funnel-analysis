-- 01 Data checks

-- 1.1 Check grain of the three fact tables: one row per application
select 'loan_application' as table_name,
       count(*) as n_rows,
       count(distinct application_id) as n_keys
from case1_finance.loan_application
union all
select 'credit_assessment', count(*), count(distinct application_id)
from case1_finance.credit_assessment
union all
select 'loan_disbursement', count(*), count(distinct application_id)
from case1_finance.loan_disbursement;

-- 1.2 Check grain of customer_profile: one row per customer
select count(*) as n_rows,
       count(distinct customer_id) as n_keys
from case1_finance.customer_profile;

-- 1.3 Check that joining all four tables does not multiply rows
select count(*) as n_rows_after_join
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
join case1_finance.customer_profile  cp on cp.customer_id    = la.customer_id;

-- 1.4 Count applications per quarter
select quarter,
       count(*) as applications
from case1_finance.loan_application
group by quarter
order by quarter;

-- 1.5 List the text values used in filters
select 'approval_status' as column_name, approval_status as value, count(*) as n
from case1_finance.credit_assessment
group by approval_status
union all
select 'risk_band', risk_band, count(*)
from case1_finance.credit_assessment
group by risk_band
union all
select 'rejection_reason', coalesce(rejection_reason, '(null)'), count(*)
from case1_finance.credit_assessment
group by rejection_reason
union all
select 'non_disbursement_reason', coalesce(non_disbursement_reason, '(null)'), count(*)
from case1_finance.loan_disbursement
group by non_disbursement_reason
union all
select 'acquisition_channel', acquisition_channel, count(*)
from case1_finance.loan_application
group by acquisition_channel
union all
select 'customer_type', customer_type, count(*)
from case1_finance.customer_profile
group by customer_type
union all
select 'occupation', occupation, count(*)
from case1_finance.customer_profile
group by occupation
order by column_name, value;

-- 1.6 List the values of disbursed_flag
select disbursed_flag,
       count(*) as n
from case1_finance.loan_disbursement
group by disbursed_flag
order by disbursed_flag;

-- 1.7 Check that no rejected application was disbursed
select ca.approval_status,
       ld.disbursed_flag,
       count(*) as n
from case1_finance.credit_assessment ca
join case1_finance.loan_disbursement ld on ld.application_id = ca.application_id
group by ca.approval_status, ld.disbursed_flag
order by 1, 2;

-- 1.8 Check the format of application_date
select distinct application_date
from case1_finance.loan_application
order by 1
limit 5;

-- 1.9 Check channel and quarter labels in marketing_performance
select channel,
       quarter,
       sum(spend) as spend,
       sum(leads) as leads
from case1_finance.marketing_performance
group by channel, quarter
order by channel, quarter;


-- 02 Funnel overview

-- 2.1 Four funnel drivers by quarter
with base as (
    select la.quarter,
           count(*)                                                       as applications,
           count(*) filter (where ca.approval_status = 'Approved')        as approved,
           count(*) filter (where ld.disbursed_flag = 1)                  as disbursed_loans,
           coalesce(sum(ld.disbursed_amount) filter (where ld.disbursed_flag = 1), 0) as disbursed_value
    from case1_finance.loan_application la
    join case1_finance.credit_assessment ca on ca.application_id = la.application_id
    join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
    group by la.quarter
)
select quarter,
       applications,
       approved,
       disbursed_loans,
       round(disbursed_value::numeric / 1e9, 1)                   as disbursed_value_bn,
       round(100.0 * approved / applications, 2)                  as approval_rate_pct,
       round(100.0 * disbursed_loans / approved, 2)               as disbursement_rate_pct,
       round(disbursed_value::numeric / disbursed_loans, 0)       as avg_disbursed_amount
from base
order by quarter;

-- 2.2 Change in each driver from Q1 to Q2
with base as (
    select la.quarter,
           count(*)                                                       as applications,
           count(*) filter (where ca.approval_status = 'Approved')        as approved,
           count(*) filter (where ld.disbursed_flag = 1)                  as disbursed_loans,
           coalesce(sum(ld.disbursed_amount) filter (where ld.disbursed_flag = 1), 0) as disbursed_value
    from case1_finance.loan_application la
    join case1_finance.credit_assessment ca on ca.application_id = la.application_id
    join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
    group by la.quarter
),
drivers as (
    select quarter,
           applications::numeric                            as applications,
           approved::numeric / applications                 as approval_rate,
           disbursed_loans::numeric / approved              as disbursement_rate,
           disbursed_value::numeric / disbursed_loans       as avg_disbursed_amount,
           disbursed_value::numeric                         as disbursed_value
    from base
)
select round(100 * (q2.applications / q1.applications - 1), 1)                  as applications_chg_pct,
       round(100 * (q2.approval_rate / q1.approval_rate - 1), 1)                as approval_rate_chg_pct,
       round(100 * (q2.approval_rate - q1.approval_rate), 1)                    as approval_rate_chg_pp,
       round(100 * (q2.disbursement_rate / q1.disbursement_rate - 1), 1)        as disbursement_rate_chg_pct,
       round(100 * (q2.disbursement_rate - q1.disbursement_rate), 1)            as disbursement_rate_chg_pp,
       round(100 * (q2.avg_disbursed_amount / q1.avg_disbursed_amount - 1), 1)  as avg_amount_chg_pct,
       round(100 * (q2.disbursed_value / q1.disbursed_value - 1), 1)            as disbursed_value_chg_pct,
       round((q2.applications / q1.applications)
             * (q2.approval_rate / q1.approval_rate)
             * (q2.disbursement_rate / q1.disbursement_rate)
             * (q2.avg_disbursed_amount / q1.avg_disbursed_amount), 3)          as product_of_ratios,
       round(q2.disbursed_value / q1.disbursed_value, 3)                        as disbursed_value_ratio
from drivers q1
join drivers q2 on q1.quarter = 'Q1' and q2.quarter = 'Q2';

-- 2.3 Funnel drivers by month
select to_char(la.application_date::date, 'YYYY-MM')                          as month,
       count(*)                                                               as applications,
       round(100.0 * count(*) filter (where ca.approval_status = 'Approved')
             / count(*), 1)                                                   as approval_rate_pct,
       round(100.0 * count(*) filter (where ld.disbursed_flag = 1)
             / nullif(count(*) filter (where ca.approval_status = 'Approved'), 0), 1) as disbursement_rate_pct,
       round((avg(ld.disbursed_amount) filter (where ld.disbursed_flag = 1))::numeric / 1e6, 1) as avg_disbursed_amount_m
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
group by 1
order by 1;


-- 03 Channel mix

-- 3.1 Channel scorecard by quarter
with base as (
    select la.quarter,
           la.acquisition_channel                                         as channel,
           count(*)                                                       as applications,
           count(*) filter (where ca.approval_status = 'Approved')        as approved,
           count(*) filter (where ld.disbursed_flag = 1)                  as disbursed_loans,
           coalesce(sum(ld.disbursed_amount) filter (where ld.disbursed_flag = 1), 0) as disbursed_value
    from case1_finance.loan_application la
    join case1_finance.credit_assessment ca on ca.application_id = la.application_id
    join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
    group by la.quarter, la.acquisition_channel
)
select quarter,
       channel,
       applications,
       round(100.0 * applications / sum(applications) over (partition by quarter), 1) as pct_of_quarter_apps,
       round(100.0 * approved / applications, 2)                                     as approval_rate_pct,
       round(100.0 * disbursed_loans / nullif(approved, 0), 2)                       as disbursement_rate_pct,
       round(disbursed_value::numeric / nullif(disbursed_loans, 0) / 1e6, 2)         as avg_disbursed_amount_m,
       round(disbursed_value::numeric / 1e9, 1)                                      as disbursed_value_bn
from base
order by channel, quarter;

-- 3.2 Change in disbursed value by channel
with v as (
    select la.acquisition_channel as channel,
           coalesce(sum(ld.disbursed_amount) filter (where la.quarter = 'Q1' and ld.disbursed_flag = 1), 0)::numeric as value_q1,
           coalesce(sum(ld.disbursed_amount) filter (where la.quarter = 'Q2' and ld.disbursed_flag = 1), 0)::numeric as value_q2
    from case1_finance.loan_application la
    join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
    group by la.acquisition_channel
)
select coalesce(channel, 'Total')                        as channel,
       round(sum(value_q1) / 1e9, 1)                     as value_q1_bn,
       round(sum(value_q2) / 1e9, 1)                     as value_q2_bn,
       round(sum(value_q2 - value_q1) / 1e9, 1)          as change_bn
from v
group by rollup (channel)
order by grouping(channel), sum(value_q2 - value_q1);

-- 3.3 Approval rate by channel and customer type
select la.quarter,
       la.acquisition_channel                                                      as channel,
       cp.customer_type,
       count(*)                                                                    as applications,
       round(100.0 * count(*) filter (where ca.approval_status = 'Approved') / count(*), 2) as approval_rate_pct
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
join case1_finance.customer_profile  cp on cp.customer_id    = la.customer_id
group by la.quarter, la.acquisition_channel, cp.customer_type
order by channel, cp.customer_type, la.quarter;

-- 3.4 Split the change in approval rate into mix and rate effects
with g as (
    select la.quarter,
           la.acquisition_channel || ' | ' || cp.customer_type                          as grp,
           count(*)::numeric                                                            as apps,
           (count(*) filter (where ca.approval_status = 'Approved'))::numeric           as approved
    from case1_finance.loan_application la
    join case1_finance.credit_assessment ca on ca.application_id = la.application_id
    join case1_finance.customer_profile  cp on cp.customer_id    = la.customer_id
    group by 1, 2
),
s as (
    select quarter,
           grp,
           apps / sum(apps) over (partition by quarter) as share,
           approved / apps                              as rate
    from g
),
w as (
    select coalesce(q1.grp, q2.grp)  as grp,
           coalesce(q1.share, 0)     as s1,
           q1.rate                   as r1,
           coalesce(q2.share, 0)     as s2,
           q2.rate                   as r2
    from (select * from s where quarter = 'Q1') q1
    full join (select * from s where quarter = 'Q2') q2 on q2.grp = q1.grp
)
select round(100 * sum(case when r1 is null then s2 * r2
                            when r2 is null then -s1 * r1
                            else (s2 - s1) * r1 end), 2)                         as mix_effect_pp,
       round(100 * sum(case when r1 is not null and r2 is not null
                            then s2 * (r2 - r1) else 0 end), 2)                  as rate_effect_pp,
       round(100 * (sum(s2 * coalesce(r2, 0)) - sum(s1 * coalesce(r1, 0))), 2)   as total_change_pp
from w;


-- 04 Customer profile

-- 4.1 Applicant profile by channel, Q2
select la.acquisition_channel                                                              as channel,
       count(*)                                                                            as applications,
       round(avg(ca.credit_score)::numeric, 1)                                             as avg_credit_score,
       round(avg(cp.monthly_income)::numeric / 1e6, 2)                                     as avg_income_m,
       round(avg(cp.age)::numeric, 1)                                                      as avg_age,
       round(100.0 * avg(case when ca.risk_band in ('D', 'E') then 1 else 0 end), 1)       as pct_band_d_e,
       round(100.0 * avg(case when cp.occupation in ('Freelancer', 'Gig worker', 'Student/part-time')
                              then 1 else 0 end), 1)                                       as pct_unstable_jobs,
       round(100.0 * avg(case when cp.customer_type = 'New' then 1 else 0 end), 1)         as pct_new_customers
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
join case1_finance.customer_profile  cp on cp.customer_id    = la.customer_id
where la.quarter = 'Q2'
group by la.acquisition_channel
order by channel;

-- 4.2 Profile and funnel by channel, quarter and customer type
select la.acquisition_channel                                                              as channel,
       la.quarter,
       cp.customer_type,
       count(*)                                                                            as applications,
       round(100.0 * count(*) filter (where ca.approval_status = 'Approved') / count(*), 2) as approval_rate_pct,
       round(100.0 * count(*) filter (where ld.disbursed_flag = 1)
             / nullif(count(*) filter (where ca.approval_status = 'Approved'), 0), 2)      as disbursement_rate_pct,
       round(avg(ca.credit_score)::numeric, 1)                                             as avg_credit_score,
       round(avg(cp.monthly_income)::numeric / 1e6, 2)                                     as avg_income_m,
       round(avg(cp.age)::numeric, 1)                                                      as avg_age,
       round(avg(la.requested_amount)::numeric / 1e6, 1)                                   as avg_requested_m,
       round((avg(ld.disbursed_amount) filter (where ld.disbursed_flag = 1))::numeric / 1e6, 1) as avg_disbursed_m
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
join case1_finance.customer_profile  cp on cp.customer_id    = la.customer_id
group by la.acquisition_channel, la.quarter, cp.customer_type
order by channel, la.quarter, cp.customer_type;

-- 4.3 Risk band mix and approval rate by channel
select la.acquisition_channel                                                              as channel,
       la.quarter,
       ca.risk_band,
       count(*)                                                                            as applications,
       round(100.0 * count(*) / sum(count(*)) over (partition by la.acquisition_channel, la.quarter), 1) as pct_of_channel_apps,
       round(100.0 * count(*) filter (where ca.approval_status = 'Approved') / count(*), 2) as approval_rate_pct
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
group by la.acquisition_channel, la.quarter, ca.risk_band
order by channel, la.quarter, ca.risk_band;

-- 4.4 Occupation mix and approval rate by channel, Q2
select la.acquisition_channel                                                              as channel,
       cp.occupation,
       count(*)                                                                            as applications,
       round(100.0 * count(*) / sum(count(*)) over (partition by la.acquisition_channel), 1) as pct_of_channel_apps,
       round(100.0 * count(*) filter (where ca.approval_status = 'Approved') / count(*), 2) as approval_rate_pct,
       round(avg(cp.monthly_income)::numeric / 1e6, 2)                                     as avg_income_m
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
join case1_finance.customer_profile  cp on cp.customer_id    = la.customer_id
where la.quarter = 'Q2'
group by la.acquisition_channel, cp.occupation
order by channel, applications desc;

-- 4.5 Rejection reasons by channel
select la.acquisition_channel                                                              as channel,
       la.quarter,
       coalesce(ca.rejection_reason, '(approved)')                                          as rejection_reason,
       count(*)                                                                            as applications,
       round(100.0 * count(*) / sum(count(*)) over (partition by la.acquisition_channel, la.quarter), 2) as pct_of_channel_apps
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
group by la.acquisition_channel, la.quarter, ca.rejection_reason
order by channel, la.quarter, applications desc;


-- 05 After approval

-- 5.1 Outcome after approval by channel
select la.acquisition_channel                                                              as channel,
       la.quarter,
       case when ld.disbursed_flag = 1 then 'Disbursed'
            else coalesce(ld.non_disbursement_reason, '(no reason recorded)') end         as outcome,
       count(*)                                                                            as approved_apps,
       round(100.0 * count(*) / sum(count(*)) over (partition by la.acquisition_channel, la.quarter), 2) as pct_of_approved
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
where ca.approval_status = 'Approved'
group by la.acquisition_channel, la.quarter, 3
order by channel, la.quarter, approved_apps desc;

-- 5.2 Reasons for not disbursing, as a share of approved applications not disbursed
select la.quarter,
       coalesce(ld.non_disbursement_reason, '(no reason recorded)')                         as reason,
       count(*)                                                                            as not_disbursed_apps,
       round(100.0 * count(*) / sum(count(*)) over (partition by la.quarter), 1)           as pct_of_not_disbursed
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
where ca.approval_status = 'Approved'
  and ld.disbursed_flag = 0
group by la.quarter, 2
order by la.quarter, not_disbursed_apps desc;

-- 5.3 Disbursement rate and share of loans by customer type
with t as (
    select la.quarter,
           cp.customer_type,
           count(*)                                       as approved_apps,
           count(*) filter (where ld.disbursed_flag = 1)  as disbursed_loans
    from case1_finance.loan_application la
    join case1_finance.credit_assessment ca on ca.application_id = la.application_id
    join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
    join case1_finance.customer_profile  cp on cp.customer_id    = la.customer_id
    where ca.approval_status = 'Approved'
    group by la.quarter, cp.customer_type
)
select quarter,
       customer_type,
       approved_apps,
       disbursed_loans,
       round(100.0 * disbursed_loans / approved_apps, 1)                                   as disbursement_rate_pct,
       round(100.0 * approved_apps / sum(approved_apps) over (partition by quarter), 1)    as pct_of_approved,
       round(100.0 * disbursed_loans / sum(disbursed_loans) over (partition by quarter), 1) as pct_of_disbursed_loans
from t
order by quarter, customer_type;

-- 5.4 Requested amount, limit and drawdown by channel
select la.acquisition_channel                                                              as channel,
       la.quarter,
       count(*)                                                                            as approved_apps,
       round(avg(la.requested_amount)::numeric / 1e6, 2)                                   as avg_requested_m,
       round(avg(ca.approved_limit)::numeric / 1e6, 2)                                     as avg_limit_m,
       round(100 * avg(ca.approved_limit::numeric / la.requested_amount::numeric), 1)               as avg_limit_to_request_pct,
       round((avg(ld.disbursed_amount) filter (where ld.disbursed_flag = 1))::numeric / 1e6, 2) as avg_disbursed_m,
       round(100 * avg(ld.disbursed_amount::numeric / ca.approved_limit::numeric)
                   filter (where ld.disbursed_flag = 1), 1)                                as avg_drawdown_pct,
       round(avg(cp.monthly_income)::numeric / 1e6, 2)                                     as avg_income_m
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
join case1_finance.customer_profile  cp on cp.customer_id    = la.customer_id
where ca.approval_status = 'Approved'
group by la.acquisition_channel, la.quarter
order by channel, la.quarter;

-- 5.5 Disbursement rate by limit as a share of the amount requested
with a as (
    select la.quarter,
           case when la.acquisition_channel = 'TikTok' then 'TikTok'
                else 'Existing channels' end                     as channel_group,
           ca.approved_limit::numeric / la.requested_amount::numeric as limit_ratio,
           ld.disbursed_flag,
           ld.non_disbursement_reason
    from case1_finance.loan_application la
    join case1_finance.credit_assessment ca on ca.application_id = la.application_id
    join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
    where ca.approval_status = 'Approved'
)
select channel_group,
       quarter,
       case when limit_ratio < 0.70 then '1 Below 70%'
            when limit_ratio < 0.90 then '2 70% to 89%'
            when limit_ratio < 1.00 then '3 90% to 99%'
            else '4 100% or more' end                                                      as limit_bucket,
       count(*)                                                                            as approved_apps,
       round(100.0 * count(*) / sum(count(*)) over (partition by channel_group, quarter), 1) as pct_of_group,
       round(100.0 * sum(disbursed_flag) / count(*), 2)                                    as disbursement_rate_pct,
       round(100.0 * count(*) filter (where non_disbursement_reason = 'Offer declined - limit too low')
             / count(*), 2)                                                                as pct_declined_limit_low
from a
group by channel_group, quarter, 3
order by channel_group, quarter, limit_bucket;


-- 06 Income chain

-- 6.1 Income spread of approved applicants by customer group
select la.quarter,
       case when cp.customer_type = 'Existing'      then '1 Existing'
            when la.acquisition_channel = 'TikTok'  then '3 New, TikTok'
            else '2 New, existing channels'
       end                                                                                 as customer_group,
       count(*)                                                                            as approved_apps,
       round(min(cp.monthly_income)::numeric / 1e6, 1)                                     as income_min_m,
       round((percentile_cont(0.25) within group (order by cp.monthly_income) / 1e6)::numeric, 1) as income_p25_m,
       round((percentile_cont(0.50) within group (order by cp.monthly_income) / 1e6)::numeric, 1) as income_median_m,
       round((percentile_cont(0.75) within group (order by cp.monthly_income) / 1e6)::numeric, 1) as income_p75_m,
       round(max(cp.monthly_income)::numeric / 1e6, 1)                                     as income_max_m,
       round(avg(cp.monthly_income)::numeric / 1e6, 1)                                     as income_avg_m,
       round(100.0 * count(*) / sum(count(*)) over (partition by la.quarter), 1)           as pct_of_approved
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
join case1_finance.customer_profile  cp on cp.customer_id    = la.customer_id
where ca.approval_status = 'Approved'
group by 1, 2
order by 1, 2;

-- 6.2 Income chain by income band
select la.quarter,
       case when cp.monthly_income < 13000000 then '1 Under 13m'
            when cp.monthly_income < 22500000 then '2 13m to 22.5m'
            else '3 22.5m and above'
       end                                                                                 as income_band,
       count(*)                                                                            as approved_apps,
       round(100.0 * count(*) / sum(count(*)) over (partition by la.quarter), 1)           as pct_of_approved,
       sum(ld.disbursed_flag)                                                              as disbursed_loans,
       round(avg(cp.monthly_income)::numeric / 1e6, 1)                                     as avg_income_m,
       round(avg(la.requested_amount)::numeric / 1e6, 1)                                   as avg_requested_m,
       round(avg(ca.approved_limit)::numeric / 1e6, 1)                                     as avg_limit_m,
       round(avg(ca.approved_limit::numeric / la.requested_amount::numeric), 3)                     as avg_limit_to_request,
       round(100.0 * avg(case when ca.approved_limit::numeric / la.requested_amount::numeric < 0.7
                              then 1 else 0 end), 1)                                       as pct_limit_below_70,
       round(100.0 * sum(ld.disbursed_flag) / count(*), 1)                                 as disbursement_rate,
       round(100.0 - 100.0 * sum(ld.disbursed_flag) / count(*), 1)                         as not_disbursed_per_100,
       round(100.0 * count(*) filter (where ld.non_disbursement_reason = 'Offer declined - limit too low')
             / count(*), 1)                                                                as pct_declined_limit_low,
       round(100.0 * count(*) filter (where ld.non_disbursement_reason = 'Offer declined - limit too low')
             / nullif(count(*) - sum(ld.disbursed_flag), 0), 1)                            as pct_of_not_disbursed_limit_low
from case1_finance.loan_application la
join case1_finance.credit_assessment ca on ca.application_id = la.application_id
join case1_finance.customer_profile  cp on cp.customer_id    = la.customer_id
join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
where ca.approval_status = 'Approved'
group by 1, 2
order by 1, 2;


-- 07 Loan size

-- 7.1 Average disbursed amount by customer type
select la.quarter,
       cp.customer_type,
       count(*) filter (where ld.disbursed_flag = 1)                                       as disbursed_loans,
       round((avg(ld.disbursed_amount) filter (where ld.disbursed_flag = 1))::numeric / 1e6, 1) as avg_disbursed_m,
       round(100.0 * count(*) filter (where ld.disbursed_flag = 1)
             / sum(count(*) filter (where ld.disbursed_flag = 1)) over (partition by la.quarter), 1) as pct_of_disbursed_loans
from case1_finance.loan_application la
join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
join case1_finance.customer_profile  cp on cp.customer_id    = la.customer_id
group by la.quarter, cp.customer_type
order by la.quarter, cp.customer_type;

-- 7.2 Income and requested amount by customer group, Q2
select case when cp.customer_type = 'Existing'      then '1 Existing'
            when la.acquisition_channel = 'TikTok'  then '3 New, TikTok'
            else '2 New, existing channels'
       end                                                                                 as customer_group,
       la.acquisition_channel                                                              as channel,
       count(*)                                                                            as applications,
       round(avg(cp.monthly_income)::numeric / 1e6, 1)                                     as avg_income_m,
       round(avg(la.requested_amount)::numeric / 1e6, 1)                                   as avg_requested_m
from case1_finance.loan_application la
join case1_finance.customer_profile cp on cp.customer_id = la.customer_id
where la.quarter = 'Q2'
group by 1, 2
order by 1, 2;


-- 08 Marketing efficiency

-- 8.1 Spend and budget share by channel
select quarter,
       channel,
       round(sum(spend)::numeric / 1e9, 2)                                                 as spend_bn,
       round((100.0 * sum(spend) / sum(sum(spend)) over (partition by quarter))::numeric, 1) as pct_of_budget
from case1_finance.marketing_performance
group by quarter, channel
order by channel, quarter;

-- 8.2 Cost per lead and cost per disbursed loan by channel
with mkt as (
    select quarter,
           channel,
           sum(spend)::numeric  as spend,
           sum(leads)::numeric  as leads
    from case1_finance.marketing_performance
    group by quarter, channel
),
fun as (
    select la.quarter,
           la.acquisition_channel                                                          as channel,
           count(*)::numeric                                                               as applications,
           (count(*) filter (where ld.disbursed_flag = 1))::numeric                        as disbursed_loans,
           coalesce(sum(ld.disbursed_amount) filter (where ld.disbursed_flag = 1), 0)::numeric as disbursed_value
    from case1_finance.loan_application la
    join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
    group by la.quarter, la.acquisition_channel
)
select f.quarter,
       f.channel,
       round(m.spend / 1e9, 2)                                     as spend_bn,
       m.leads,
       f.applications,
       f.disbursed_loans,
       round(100 * f.applications / nullif(m.leads, 0), 2)         as lead_to_app_pct,
       round(m.spend / nullif(m.leads, 0), 0)                      as cost_per_lead,
       round(m.spend / nullif(f.disbursed_loans, 0), 0)            as cost_per_disbursed_loan,
       round(f.disbursed_value / nullif(m.spend, 0), 1)            as disbursed_value_per_1bn_spend_bn
from fun f
left join mkt m on m.quarter = f.quarter and m.channel = f.channel
order by f.channel, f.quarter;

-- 8.3 Company cost per lead against cost per disbursed loan
with mkt as (
    select quarter,
           sum(spend)::numeric as spend,
           sum(leads)::numeric as leads
    from case1_finance.marketing_performance
    group by quarter
),
fun as (
    select la.quarter,
           count(*)::numeric                                        as applications,
           (count(*) filter (where ld.disbursed_flag = 1))::numeric as disbursed_loans
    from case1_finance.loan_application la
    join case1_finance.loan_disbursement ld on ld.application_id = la.application_id
    group by la.quarter
),
t as (
    select f.quarter,
           m.spend,
           m.leads,
           f.applications,
           f.disbursed_loans,
           m.spend / m.leads            as cost_per_lead,
           m.spend / f.disbursed_loans  as cost_per_disbursed_loan
    from fun f
    join mkt m on m.quarter = f.quarter
)
select q1.leads                                                                            as leads_q1,
       q2.leads                                                                            as leads_q2,
       round(100 * (q2.leads / q1.leads - 1), 1)                                           as leads_chg_pct,
       round(100 * q1.applications / q1.leads, 2)                                          as lead_to_app_q1_pct,
       round(100 * q2.applications / q2.leads, 2)                                          as lead_to_app_q2_pct,
       round(q1.cost_per_lead, 0)                                                          as cost_per_lead_q1,
       round(q2.cost_per_lead, 0)                                                          as cost_per_lead_q2,
       round(100 * (q2.cost_per_lead / q1.cost_per_lead - 1), 1)                           as cost_per_lead_chg_pct,
       round(q1.cost_per_disbursed_loan, 0)                                                as cost_per_disbursed_loan_q1,
       round(q2.cost_per_disbursed_loan, 0)                                                as cost_per_disbursed_loan_q2,
       round(100 * (q2.cost_per_disbursed_loan / q1.cost_per_disbursed_loan - 1), 1)       as cost_per_disbursed_loan_chg_pct
from t q1
join t q2 on q1.quarter = 'Q1' and q2.quarter = 'Q2';
