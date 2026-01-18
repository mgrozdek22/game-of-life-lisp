(ql:quickload :ltk)

(load "src/life.lisp")

(defparameter *cell-size* 20)
(defparameter *running* nil)
(defparameter *tick-ms* 120)

(defvar *world* nil)
(defvar *rects* nil)

(defparameter *generation* 0)
(defparameter *born-last* 0)
(defparameter *died-last* 0)

(defun gui-init-rects (canvas)
  (setf *rects* (make-array (list *width* *height*)))
  (dotimes (y *height*)
    (dotimes (x *width*)
      (let* ((x0 (* x *cell-size*))
             (y0 (* y *cell-size*))
             (x1 (+ x0 *cell-size*))
             (y1 (+ y0 *cell-size*))
             (id (ltk:create-rectangle canvas x0 y0 x1 y1)))
        (ltk:itemconfigure canvas id "outline" "#444")
        (ltk:itemconfigure canvas id "fill" "white")
        (setf (aref *rects* x y) id)))))

(defun gui-render (canvas)
  (dotimes (y *height*)
    (dotimes (x *width*)
      (let ((id (aref *rects* x y)))
        (ltk:itemconfigure canvas id "fill"
                           (if (alive-p *world* x y) "black" "white"))))))

(defun pixel->cell (px py)
  (values (floor px *cell-size*)
          (floor py *cell-size*)))

(defun toggle-cell (x y)
  (when (in-bounds-p x y)
    (if (alive-p *world* x y)
        (set-dead *world* x y)
        (set-alive *world* x y))))

(defun reset-stats ()
  (setf *generation* 0
        *born-last* 0
        *died-last* 0))

(defun update-stats-labels (lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)
  (let* ((alive (alive-count-in-bounds *world*))
         (total (* *width* *height*))
         (dead (- total alive))
         (dens (* 100.0 (/ alive (max 1 total)))))
    (setf (ltk:text lbl-gen)   (format nil "Generacija: ~d" *generation*))
    (setf (ltk:text lbl-live)  (format nil "Žive: ~d" alive))
    (setf (ltk:text lbl-dead)  (format nil "Mrtve: ~d" dead))
    (setf (ltk:text lbl-dens)  (format nil "Gustoća: ~,1f%%" dens))
    (setf (ltk:text lbl-delta) (format nil "+~d / -~d" *born-last* *died-last*))
    (setf (ltk:text lbl-tick)  (format nil "Tick: ~d ms" *tick-ms*))))

(defun gui-step (canvas lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)
  (let ((old *world*)
        (new (life-step *world*)))
    (multiple-value-bind (b d) (step-stats old new)
      (setf *born-last* b
            *died-last* d))
    (setf *world* new)
    (incf *generation*)
    (gui-render canvas)
    (update-stats-labels lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)))

(defun gui-loop (canvas lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)
  (when *running*
    (gui-step canvas lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)
    (ltk:after *tick-ms*
               (lambda ()
                 (gui-loop canvas lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)))))

(defun start (canvas lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)
  (unless *running*
    (setf *running* t)
    (gui-loop canvas lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)))

(defun stop ()
  (setf *running* nil))

(defun life-gui ()
  (setf *world* (make-world))
  (random-seed *world* 0.25)
  (reset-stats)

  (ltk:with-ltk ()
    (let* ((w (* *width* *cell-size*))
           (h (* *height* *cell-size*))
           (root ltk:*tk*)

           (top  (make-instance 'ltk:frame :master root))
           (btns (make-instance 'ltk:frame :master top))
           (main (make-instance 'ltk:frame :master top))

           (canvas (make-instance 'ltk:canvas :master main
                                  :width w :height h :background "white"))
           (stats (make-instance 'ltk:frame :master main))

           (lbl-gen   (make-instance 'ltk:label :master stats :text "Generacija: 0"))
           (lbl-live  (make-instance 'ltk:label :master stats :text "Žive: 0"))
           (lbl-dead  (make-instance 'ltk:label :master stats :text "Mrtve: 0"))
           (lbl-dens  (make-instance 'ltk:label :master stats :text "Gustoća: 0%"))
           (lbl-delta (make-instance 'ltk:label :master stats :text "+0 / -0"))
           (lbl-tick  (make-instance 'ltk:label :master stats :text "Tick: 120 ms")))

      (ltk:pack top  :side :top :fill :both :expand t)
      (ltk:pack btns :side :top :fill :x)

      (ltk:pack main   :side :top :fill :both :expand t)
      (ltk:pack canvas :side :left)
      (ltk:pack stats  :side :right :fill :y :padx 12 :pady 12)

      (dolist (lbl (list lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick))
        (ltk:pack lbl :side :top :anchor :w :pady 4))

      (dolist (b (list
                  (make-instance 'ltk:button :master btns :text "Start"
                                 :command (lambda ()
                                            (start canvas lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)))
                  (make-instance 'ltk:button :master btns :text "Stop"
                                 :command #'stop)
                  (make-instance 'ltk:button :master btns :text "Step"
                                 :command (lambda ()
                                            (gui-step canvas lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)))
                  (make-instance 'ltk:button :master btns :text "Clear"
                                 :command (lambda ()
                                            (stop)
                                            (clear-world *world*)
                                            (reset-stats)
                                            (gui-render canvas)
                                            (update-stats-labels lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)))
                  (make-instance 'ltk:button :master btns :text "Random"
                                 :command (lambda ()
                                            (stop)
                                            (random-seed *world* 0.25)
                                            (reset-stats)
                                            (gui-render canvas)
                                            (update-stats-labels lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)))

                  (make-instance 'ltk:button :master btns :text "Glider"
                                 :command (lambda ()
                                            (add-glider *world* 2 2)
                                            (setf *born-last* 0 *died-last* 0)
                                            (gui-render canvas)
                                            (update-stats-labels lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)))

                  (make-instance 'ltk:button :master btns :text "Blinker"
                                 :command (lambda ()
                                            (add-blinker *world*
                                                         (max 0 (- (floor *width* 2) 1))
                                                         (floor *height* 2))
                                            (setf *born-last* 0 *died-last* 0)
                                            (gui-render canvas)
                                            (update-stats-labels lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)))))
        (ltk:pack b :side :left :padx 6 :pady 6))

      (let ((speed-scale
              (make-instance 'ltk:scale :master btns
                             :from 20 :to 400
                             :length 220
                             :command (lambda (val)
                                        (setf *tick-ms* (round val))
                                        (update-stats-labels lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)))))
        (setf (ltk:value speed-scale) *tick-ms*)
        (ltk:pack speed-scale :side :left :padx 16 :pady 6))

      (gui-init-rects canvas)
      (gui-render canvas)
      (update-stats-labels lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)

      (ltk:bind canvas "<Button-1>"
                (lambda (event)
                  (multiple-value-bind (cx cy)
                      (pixel->cell (ltk:event-x event) (ltk:event-y event))
                    (toggle-cell cx cy)
                    (gui-render canvas)
                    (setf *born-last* 0 *died-last* 0)
                    (update-stats-labels lbl-gen lbl-live lbl-dead lbl-dens lbl-delta lbl-tick)))))))

(life-gui)
