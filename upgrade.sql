-- Run once, after setup.sql
alter table enquiries alter column user_id drop not null;
alter table enquiries add interest text check(length(interest)<=50), add area text check(length(area)<=50),
  add budget text check(length(budget)<=50), add visit_date date;
drop policy e1 on enquiries;
create policy e1 on enquiries for insert to anon, authenticated
  with check(user_id is not distinct from auth.uid() and status='new');
grant insert on enquiries to anon;
