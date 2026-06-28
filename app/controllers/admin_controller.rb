require "date"
require "json"
require "socket"

class AdminController < ApplicationController
before_action :authenticate_user!

  def admin
    @month_calendar = calendar(Date.today.to_s)
    @weeks = @month_calendar
    @week_format = [ "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" ]
  end

  # Admin workers actions

  def admin_workers
    @workers = Worker.all.order(:company)
  end

  def show_worker
    @worker = Worker.find(params[:id])
    @workdays = Workday.where(worker_id: @worker.id).order(date: :desc)
    @lan_ip = Socket.ip_address_list.find { |ai| ai.ipv4_private? }&.ip_address
  end

  def new_worker
    @worker = Worker.new
  end

  def create_worker
    @worker = Worker.new(worker_params)
    @worker.active = true
    if @worker.save
      redirect_to admin_workers_path, notice: "Worker created successfully."
    else
      render :new_worker, status: :unprocessable_entity
    end
  end

  def edit_worker
    @worker = Worker.find(params[:id])
  end

  def update_worker
    @worker = Worker.find(params[:id])
    if @worker.update(worker_params)
      redirect_to admin_workers_path, notice: "Worker updated successfully."
    else
      render :edit_worker, status: :unprocessable_entity
    end
  end

  def destroy_worker
    @worker = Worker.find(params[:id])
    @worker.destroy
    redirect_to admin_workers_path, notice: "Worker deleted successfully."
  end

  # Workdays actions

  def admin_workday
    # @date = params[:id] ? params[:id].to_date : Date.today.all_day
    @date = Date.parse(params[:id]).all_day
    @entries = Workday.where(date: @date)
  end

  def workday
    @workday = Workday.all.where(date: params[:id])
  end

  def new_workday
    @worker = Worker.find(params[:id])
    @workday = Workday.new
  end

  def create_workday
    wday_parse = Date.parse(workday_params[:date]).all_day

    @check_workday = Workday.find_by(worker_id: params[:id], date: wday_parse)

    cin = Time.zone.parse("#{workday_params[:date]} / 08:00").getlocal

    cout = Time.zone.parse("#{workday_params[:date]} / 17:00").getlocal

    if @check_workday
      redirect_to admin_worker_path(params[:id]), alert: "Workday for this date already exists."
    else
      @worker = Worker.find(params[:id])
      @workday = Workday.create(worker_id: @worker.id, checkin: cin, checkout: cout, date: workday_params[:date])

      if @workday.save
        redirect_to admin_worker_path(@worker), notice: "Workday created successfully."
      else
        @workers = Worker.all
        render :new_workday, status: :unprocessable_entity
      end
    end
  end

  def edit_workday
    @workers = Worker.find(params[:id])
    @workday = Workday.find(params[:id])
    @start = @workday.checkin
    @end = @workday.checkout
    @overtime = @workday.overtime ? @workday.overtime : 0
  end

  def update_workday
    @workday = Workday.find(params[:id])
    @update = {
      checkin: "#{workday_params[:m1]} - #{workday_params[:m2]}",
      overtime: workday_params[:overtime]
    }
    if @workday.update(@update)

      redirect_to admin_worker_path(@workday.worker_id), notice: "Workday updated successfully."
    else
      @workers = Worker.all
      render :edit_workday, status: :unprocessable_entity
    end
  end

  def destroy_workday
    @workday = Workday.find(params[:id])
    @workday.destroy
    redirect_to admin_workdays_path, notice: "Workday deleted successfully."
  end

  private

  def workday_params
    params.require(:workday).permit(:date, :m1, :m2, :m3, :overtime)
  end

  def worker_params
    params.require(:worker).permit(:name, :company, :active)
  end

  def calendar(date)
    file_path = Rails.root.join("public", "month.json")
    json_string = File.read(file_path)
    file_data = JSON.parse(json_string)
    if file_data["month"] == Date.today.month
      file_data
    else
      today = Date.parse(date)
      mon = today.mon - 1

      pmon = mon == 0 ? 11 : mon - 1

      nmon = mon == 11 ? 0 : mon + 1

      year = [
        31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31
      ]

      firstday = "#{today.year}-#{(mon + 1)}-1"
      wday = Date.parse(firstday).wday
      wday = wday.positive? ? wday - 1 : 6

      premon = ((year[pmon] - wday)..year[pmon]).to_a

      premon.map! { |d| "#{(pmon + 1)}/#{d}" }

      cmon = (1..year[mon]).to_a
      cmon.map! { |d| "#{mon + 1}/#{d}" }

      nexmon = (1..14).to_a
      nexmon.map! { |d| "#{(nmon + 1)}/#{d}" }

      fmon = premon + cmon + nexmon

      mon_arr = [ fmon[0..6], fmon[7..13], fmon[14..20], fmon[21..27], fmon[28..34], fmon[35..41] ]

      mounth_data = {
        "month": mon + 1,
        "weeks": mon_arr
      }
      mounth_JSON = JSON.generate(mounth_data)
      File.open(file_path, "w") do |file|
        file.write(mounth_JSON)
      end
      mounth_JSON
    end
  end
end
