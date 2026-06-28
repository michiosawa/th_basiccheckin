class PageController < ApplicationController
  def main
    date = Date.today.all_day

    @entries = Workday.where(date: date)
  end

  def workers
    @workers = Worker.where(active: true).order(:company)
  end

  def worker
    @worker = Worker.find(params[:id])
    @workday = Workday.find_by(worker_id: @worker.id, date: Date.today.all_day)

    @lasthc = Workday.find_by(worker_id: @worker.id)
    # hc =
    @hc = @lasthc && @lasthc.healthcheck ? @lasthc.healthcheck.split : [ "0" ] * 13
    @press = @hc[5]
    if @lasthc
      @press = @hc[5].split("/")
    else
      @press = [ 0, 0 ]
    end
  end

  def start_workday
    @worker = Worker.find(params[:id])
    time = Time.new
    p time
    hc = [ "0" ] * 13
    hc[0] = workday_params[:m1]
    hc[1] = workday_params[:m2]
    hc[2] = workday_params[:m3]
    hc[3] = workday_params[:m4]
    hc[4] = workday_params[:temp]
    hc[5] = "#{workday_params[:maxp]}/#{workday_params[:minp]}"
    hc[12] = workday_params[:m5]

    if @workday
      redirect_to workers_path(@worker.id)
    else
      @workday = Workday.new(
        date: Date.today,
        checkin: time.strftime("%H:%M"),
        # start: checkin_time,          # uncomment if you want this field
        worker_id: @worker.id,          # better to use worker_id
        healthcheck: hc.join(" ")
      )
      p @workday
    end
    if @workday.save
      redirect_to worker_path(@worker), notice: "Workday started successfully!"
    else
      redirect_to worker_path(@worker), alert: "Failed to start workday."
    end
  end

  def end_workday
    @worker = Worker.find(params[:id])
    time = Time.new
    st = "#{time.hour}:#{time.min}"

    if time > Time.parse("16:00") && time < Time.parse("17:00")
      time = Time.parse("17:00")
    end

    @workday = Workday.find_by(worker_id: @worker.id, date: Date.today.all_day)


    hc = @workday.healthcheck.split
    hc[6] = workday_params[:m1]
    hc[7] = workday_params[:m2]
    hc[8] = workday_params[:m3]
    hc[9] = workday_params[:m4]
    hc[10] = workday_params[:temp]
    hc[11] = "#{workday_params[:maxp]}/#{workday_params[:minp]}"
    if @workday
      @workday.checkout = time.strftime("%H:%M")
      @workday.healthcheck = hc.join(" ")
      @workday.save
      redirect_to worker_path(@worker)
    else
      redirect_to worker_path(@worker)
    end
  end

  def delete_workday
    @worker = Worker.find(params[:id])
    @workday = Workday.find_by(worker_id: @worker.id, date: Date.today.all_day)
    if @workday
      @workday.destroy
      redirect_to worker_path(@worker), notice: "Workday deleted successfully."
    else
      redirect_to worker_path(@worker), alert: "No workday found to delete."
    end
  end

  private

  def workday_params
    params.require(:workday).permit(:checkin, :healthcheck, :overtime, :date, :worker_id, :m1, :m2, :m3, :m4, :m5, :temp, :minp, :maxp)
  end
end
