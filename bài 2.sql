/*
phần a: phân tích sự cố giao dịch

việc bệnh nhân bị mất khỏi danh sách nội trú
đã vi phạm tính consistency trong acid.

consistency yêu cầu dữ liệu phải luôn nhất quán
trước và sau transaction.

trong trường hợp này:
- giường cũ đã bị giải phóng
- giường mới chưa được gán

=> hệ thống xuất hiện dữ liệu sai lệch
=> bệnh nhân không nằm ở bất kỳ giường nào.
*/


delimiter //
/* tạo lại stored procedure mới */

create procedure TransferBed(
    in p_patient_id int,
    in p_new_bed_id int
)
begin
    /* nếu có lỗi xảy ra thì rollback */

    declare exit handler for sqlexception
    begin
        rollback;
    end;

    /* bắt đầu transaction */
    start transaction;

    /* bước 1: giải phóng giường cũ */
    update Beds
    set patient_id = null
    where patient_id = p_patient_id;

    /* bước 2: gán bệnh nhân vào giường mới */
    update Beds
    set patient_id = p_patient_id
    where bed_id = p_new_bed_id;

    /* lưu dữ liệu nếu mọi thao tác thành công */
    commit;

end //

delimiter ;